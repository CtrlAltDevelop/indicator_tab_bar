part of 'line_tab_indicator.dart';

class _LineTabIndicatorPainter extends BoxPainter {
  _LineTabIndicatorPainter(this.decoration)
    : _outlinePaint = _outlineFor(decoration),
      _trackPaint = decoration.trackColor == null
          ? null
          : (Paint()..color = decoration.trackColor!),
      _backgroundPaint = decoration.backgroundColor == null
          ? null
          : (Paint()..color = decoration.backgroundColor!),
      _borderPaint =
          decoration.backgroundBorder.style == BorderStyle.none ||
              decoration.backgroundBorder.width <= 0
          ? null
          : (decoration.backgroundBorder.toPaint());

  final LineTabIndicator decoration;

  /// The bar and direction the cached [_paint]'s shader was built for.
  Rect? _shadedRect;
  TextDirection? _shadedDirection;
  Paint? _paint;

  /// The bar at the origin for the size and direction last painted. Alignment,
  /// insets and clamping resolve the same way every frame a tab is dragged
  /// over, so they are done once per size and the result shifted by the offset.
  Size? _barSize;
  TextDirection? _barDirection;
  double? _barWidth;
  RRect? _bar;
  RRect? _track;

  /// The pill and direction the cached background shader was built for.
  Rect? _backgroundRect;
  TextDirection? _backgroundDirection;
  Paint? _backgroundShader;

  final Paint? _outlinePaint;
  final Paint? _backgroundPaint;
  final Paint? _trackPaint;
  final Paint? _borderPaint;

  late final List<Paint> _backgroundShadowPaints = <Paint>[
    for (final BoxShadow s in decoration.backgroundShadows) s.toPaint(),
  ];

  /// One paint per shadow, built once: `BoxShadow.toPaint` allocates a `Paint`
  /// and a `MaskFilter` on every call, and the decoration is immutable.
  late final List<Paint> _shadowPaints = <Paint>[
    for (final BoxShadow s in decoration.shadows) s.toPaint(),
  ];

  static Paint? _outlineFor(LineTabIndicator decoration) {
    final Color? color = decoration.outlineColor;
    if (color == null || decoration.outlineWidth <= 0) return null;
    return Paint()
      ..style = PaintingStyle.stroke
      ..color = color
      ..strokeWidth = decoration.outlineWidth;
  }

  RRect _barAt(Size size, TextDirection? direction) {
    final double? width = decoration._tabWidth;
    if (_bar == null ||
        _barSize != size ||
        _barDirection != direction ||
        _barWidth != width) {
      _barWidth = width;
      _barSize = size;
      _barDirection = direction;
      _bar = decoration._rrectFor(Offset.zero & size, direction);
      _track = _trackPaint == null
          ? null
          : decoration._rrectFor(
              Offset.zero & size,
              direction,
              fullWidth: true,
            );
    }
    return _bar!;
  }

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final Size? size = configuration.size;
    // `TabBar` always lays the indicator out against a sized tab, but
    // `ImageConfiguration.size` is nullable for decorations painted elsewhere.
    if (size == null) return;

    _paintBackground(canvas, offset & size, configuration.textDirection);
    final RRect bar = _barAt(size, configuration.textDirection);
    if (_trackPaint != null) {
      canvas.drawRRect(_track!.shift(offset), _trackPaint);
    }
    final RRect rrect = decoration._stretched(bar.shift(offset));
    final TextDirection? direction = configuration.textDirection;
    final Paint fill = _paintFor(rrect.outerRect, direction);
    final Color? tabColor = decoration.gradient == null
        ? decoration._tabColor
        : null;
    if (tabColor != null) fill.color = tabColor;
    if (decoration.shape == LineTabIndicatorShape.bar) {
      final List<RRect> segments = decoration._segments(rrect);
      _paintShadows((BoxShadow shadow, Paint paint) {
        for (final RRect segment in segments) {
          canvas.drawRRect(
            segment.shift(shadow.offset).inflate(shadow.spreadRadius),
            paint,
          );
        }
      });
      for (final RRect segment in segments) {
        canvas.drawRRect(segment, fill);
        if (_outlinePaint != null) canvas.drawRRect(segment, _outlinePaint);
      }
    } else {
      _paintShadows((BoxShadow shadow, Paint paint) {
        final RRect grown = rrect
            .shift(shadow.offset)
            .inflate(shadow.spreadRadius);
        canvas.drawPath(decoration._pathFor(grown, direction), paint);
      });
      final Path path = decoration._pathFor(rrect, direction);
      canvas.drawPath(path, fill);
      if (_outlinePaint != null) canvas.drawPath(path, _outlinePaint);
    }
  }

  void _paintBackground(Canvas canvas, Rect rect, TextDirection? direction) {
    final Gradient? gradient = decoration.backgroundGradient;
    if (_backgroundPaint == null &&
        gradient == null &&
        _borderPaint == null &&
        decoration.backgroundShadows.isEmpty) {
      return;
    }
    final Rect tab = decoration.backgroundInsets
        .resolve(direction ?? TextDirection.ltr)
        .deflateRect(rect);
    final double r = math.max(
      0.0,
      math.min(
        decoration.backgroundRadius,
        math.min(tab.width, tab.height) / 2,
      ),
    );
    final RRect pill = RRect.fromRectAndRadius(tab, Radius.circular(r));
    for (int i = 0; i < decoration.backgroundShadows.length; i++) {
      final BoxShadow shadow = decoration.backgroundShadows[i];
      canvas.drawRRect(
        pill.shift(shadow.offset).inflate(shadow.spreadRadius),
        _backgroundShadowPaints[i],
      );
    }
    if (gradient != null) {
      if (_backgroundShader == null ||
          _backgroundRect != tab ||
          _backgroundDirection != direction) {
        _backgroundRect = tab;
        _backgroundDirection = direction;
        _backgroundShader?.shader?.dispose();
        _backgroundShader = Paint()
          ..shader = gradient.createShader(tab, textDirection: direction);
      }
      canvas.drawRRect(pill, _backgroundShader!);
    } else if (_backgroundPaint != null) {
      canvas.drawRRect(pill, _backgroundPaint);
    }
    if (_borderPaint != null) {
      canvas.drawRRect(
        pill.deflate(decoration.backgroundBorder.width / 2),
        _borderPaint,
      );
    }
  }

  void _paintShadows(void Function(BoxShadow shadow, Paint paint) draw) {
    final List<BoxShadow> shadows = decoration.shadows;
    for (int i = 0; i < shadows.length; i++) {
      draw(shadows[i], _shadowPaints[i]);
    }
  }

  @override
  void dispose() {
    _paint?.shader?.dispose();
    _paint = null;
    _backgroundShader?.shader?.dispose();
    _backgroundShader = null;
    super.dispose();
  }

  /// The fill for a bar occupying [rect].
  ///
  /// A gradient shader is tied to the rect it was made for, so it is rebuilt
  /// as the bar moves between tabs and reused while it sits still.
  Paint _paintFor(Rect rect, TextDirection? textDirection) {
    final Gradient? gradient = decoration.gradient;
    if (gradient == null) {
      return _paint ??= (Paint()..color = decoration.color);
    }
    // A directional gradient resolves differently per direction, so the
    // direction is part of what the cached shader was built for.
    if (_paint == null ||
        _shadedRect != rect ||
        _shadedDirection != textDirection) {
      _shadedRect = rect;
      _shadedDirection = textDirection;
      // Each shader holds native memory until disposed, and a bar sliding
      // between tabs builds a new one every frame.
      _paint?.shader?.dispose();
      _paint = Paint()
        ..shader = gradient.createShader(rect, textDirection: textDirection);
    }
    return _paint!;
  }
}
