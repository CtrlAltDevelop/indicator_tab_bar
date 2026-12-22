import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// What a [LineTabIndicator] draws.
enum LineTabIndicatorShape {
  /// A rounded bar.
  bar,

  /// A pointer [LineTabIndicator.indicatorWidth] wide and
  /// [LineTabIndicator.strokeWidth] tall, its tip towards the label: up when
  /// aligned to the bottom or middle, down when aligned to the top. It ignores
  /// [LineTabIndicator.radius] and the dashes.
  triangle,
}

/// A [Decoration] for `TabBar.indicator` that draws a short bar of a **fixed
/// width**, by default centred under the tab, instead of one stretched across
/// it.
///
/// `TabBar` sizes its indicator from `TabBarIndicatorSize`, which offers a
/// choice between the width of the whole tab and the width of its label — both
/// of which move as the labels do. This one is neither: [indicatorWidth] is the
/// width it draws, whatever the tab underneath measures, so a row of tabs with
/// labels of very different lengths still gets underlines of one length.
///
/// ```dart
/// TabBar(
///   indicatorSize: TabBarIndicatorSize.label,
///   indicator: const LineTabIndicator(
///     color: Color(0xFF2F6BFF),
///     strokeWidth: 3,
///     indicatorWidth: 20,
///     radius: 4,
///   ),
///   tabs: const [Tab(text: 'Spot'), Tab(text: 'Futures')],
/// )
/// ```
///
/// The bar is a rounded rectangle [strokeWidth] tall and exactly
/// [indicatorWidth] wide, placed inside the tab by [alignment] — bottom centre
/// unless told otherwise — within the rect [insets] leaves. [radius] rounds its
/// corners, clamped to half the height: at or above `strokeWidth / 2` the ends
/// are semicircles and rounding further has nothing left to round.
///
/// [LineTabIndicator.gradient] fills the bar with a [Gradient] instead of a
/// flat colour, for an underline that shades along its length.
@immutable
class LineTabIndicator extends Decoration {
  /// Creates a fixed-width tab indicator filled with [color].
  ///
  /// A [gradient] given as well paints over the colour; [LineTabIndicator.gradient]
  /// is the shorter way to ask for that.
  const LineTabIndicator({
    required this.color,
    this.gradient,
    this.strokeWidth = 3.0,
    this.indicatorWidth = 50.0,
    this.widthFactor,
    this.radius = 0.0,
    this.alignment = Alignment.bottomCenter,
    this.insets = EdgeInsets.zero,
    this.shadows = const <BoxShadow>[],
    this.elasticStretch = 0.0,
    this.stretchAnimation,
    this.outlineColor,
    this.outlineWidth = 0.0,
    this.attached = false,
    this.backgroundColor,
    this.backgroundRadius = 0.0,
    this.backgroundInsets = EdgeInsets.zero,
    this.trackColor,
    this.shape = LineTabIndicatorShape.bar,
    this.dashLength = 0.0,
    this.dashGap = 0.0,
    this.tabColors,
    this.minWidth,
    this.maxWidth,
  }) : assert(strokeWidth >= 0, 'strokeWidth must not be negative'),
       assert(indicatorWidth >= 0, 'indicatorWidth must not be negative'),
       assert(radius >= 0, 'radius must not be negative'),
       assert(
         widthFactor == null || widthFactor >= 0,
         'widthFactor must not be negative',
       ),
       assert(elasticStretch >= 0, 'elasticStretch must not be negative'),
       assert(outlineWidth >= 0, 'outlineWidth must not be negative'),
       assert(backgroundRadius >= 0, 'backgroundRadius must not be negative'),
       assert(dashLength >= 0, 'dashLength must not be negative'),
       assert(dashGap >= 0, 'dashGap must not be negative'),
       assert(
         minWidth == null || minWidth >= 0,
         'minWidth must not be negative',
       ),
       assert(
         maxWidth == null || maxWidth >= (minWidth ?? 0),
         'maxWidth must not be less than minWidth',
       );

  /// Creates a fixed-width tab indicator filled with [gradient].
  ///
  /// [color] is transparent, so a bar that lerps to or from this one fades the
  /// gradient in or out rather than crossing through a flat colour.
  const LineTabIndicator.gradient({
    required Gradient this.gradient,
    this.strokeWidth = 3.0,
    this.indicatorWidth = 50.0,
    this.widthFactor,
    this.radius = 0.0,
    this.alignment = Alignment.bottomCenter,
    this.insets = EdgeInsets.zero,
    this.shadows = const <BoxShadow>[],
    this.elasticStretch = 0.0,
    this.stretchAnimation,
    this.outlineColor,
    this.outlineWidth = 0.0,
    this.attached = false,
    this.backgroundColor,
    this.backgroundRadius = 0.0,
    this.backgroundInsets = EdgeInsets.zero,
    this.trackColor,
    this.shape = LineTabIndicatorShape.bar,
    this.dashLength = 0.0,
    this.dashGap = 0.0,
    this.tabColors,
    this.minWidth,
    this.maxWidth,
  }) : color = const Color(0x00000000),
       assert(strokeWidth >= 0, 'strokeWidth must not be negative'),
       assert(indicatorWidth >= 0, 'indicatorWidth must not be negative'),
       assert(radius >= 0, 'radius must not be negative'),
       assert(
         widthFactor == null || widthFactor >= 0,
         'widthFactor must not be negative',
       ),
       assert(elasticStretch >= 0, 'elasticStretch must not be negative'),
       assert(outlineWidth >= 0, 'outlineWidth must not be negative'),
       assert(backgroundRadius >= 0, 'backgroundRadius must not be negative'),
       assert(dashLength >= 0, 'dashLength must not be negative'),
       assert(dashGap >= 0, 'dashGap must not be negative'),
       assert(
         minWidth == null || minWidth >= 0,
         'minWidth must not be negative',
       ),
       assert(
         maxWidth == null || maxWidth >= (minWidth ?? 0),
         'maxWidth must not be less than minWidth',
       );

  /// The colour the bar is filled with.
  ///
  /// Ignored while [gradient] is non-null, which paints over it — but still
  /// what a lerp between a gradient bar and a flat one fades through.
  final Color color;

  /// A gradient to fill the bar with, in place of [color].
  ///
  /// Laid out across the bar itself, not across the tab, so a
  /// [LinearGradient] runs over exactly [indicatorWidth] logical pixels.
  final Gradient? gradient;

  /// The height of the bar, in logical pixels.
  final double strokeWidth;

  /// The width of the bar, in logical pixels.
  ///
  /// Independent of the tab it sits under: a tab narrower than this gets an
  /// indicator that overhangs it evenly on both sides.
  final double indicatorWidth;

  /// When non-null, the bar is this fraction of the tab's width instead of
  /// [indicatorWidth] — `0.5` is half the tab, `1.0` the whole of it.
  ///
  /// Where [indicatorWidth] gives every tab one length, this gives every tab
  /// one proportion, so the bar grows and shrinks with the tab it sits under.
  final double? widthFactor;

  /// The corner radius of the bar, clamped to `strokeWidth / 2`.
  ///
  /// `0` — the default — gives square ends.
  final double radius;

  /// Where the bar sits within the tab, after [insets] are taken off.
  ///
  /// Defaults to [Alignment.bottomCenter], an underline on the bottom edge.
  /// [Alignment.topCenter] makes it an overline instead, for a `TabBar` that
  /// sits below what it selects; [AlignmentDirectional.bottomStart] tucks it
  /// under the leading edge of the label and flips with the reading direction.
  final AlignmentGeometry alignment;

  /// Deflates the rect the bar is aligned within.
  ///
  /// `EdgeInsets.only(bottom: 6)` lifts an underline 6 logical pixels clear of
  /// the bottom edge — room for the `TabBar` divider to show through beneath
  /// it.
  final EdgeInsetsGeometry insets;

  /// Shadows cast by the bar, painted beneath it, first to last.
  ///
  /// A shadow with a zero offset and a blur is a glow around the bar. The
  /// shadow follows the bar's shape, [radius] included, and fades with it.
  final List<BoxShadow> shadows;

  /// How far the bar stretches while the selection moves between two tabs, as
  /// a fraction of its width: `1` doubles it half way across.
  ///
  /// `0` — the default — keeps the bar one width throughout. It only has an
  /// effect together with [stretchAnimation].
  final double elasticStretch;

  /// The animation that tells the bar how far between two tabs the selection
  /// is — `TabController.animation`, whose value is the fractional tab index.
  ///
  /// The bar is at its normal width on whole values and its widest half way
  /// between them, so it stretches on the way out and snaps back on arrival,
  /// following a swipe as well as a tap. `TabBar` already repaints on that
  /// animation, so nothing is listened to here. Not part of a lerp: the result
  /// keeps this one's, falling back to the other side's.
  final Animation<double>? stretchAnimation;

  /// The colour of a line drawn around the bar, over its fill; null for none.
  final Color? outlineColor;

  /// The width of the [outlineColor] line, in logical pixels. `0` draws none.
  final double outlineWidth;

  /// Rounds only the corners that face the label: the top two of a bar aligned
  /// to the bottom, the bottom two of one aligned to the top.
  ///
  /// The corners on the tab's edge stay square, so the bar reads as growing out
  /// of that edge. A bar aligned to the vertical middle rounds all four. Has no
  /// effect while [radius] is `0`.
  final bool attached;

  /// The fill of a pill drawn behind the bar, over the whole tab; null for none.
  ///
  /// It makes the indicator two layers: this background, then the bar on top.
  final Color? backgroundColor;

  /// The corner radius of the background pill, clamped to half its shorter side.
  final double backgroundRadius;

  /// Deflates the tab rect the background pill fills.
  final EdgeInsetsGeometry backgroundInsets;

  /// The colour of a track the bar slides along: the same bar, but as wide as
  /// the tab inside [insets], drawn beneath it. Null for none.
  final Color? trackColor;

  /// What is drawn: a bar, or a pointer.
  final LineTabIndicatorShape shape;

  /// The length of each segment of a dashed bar. The bar is solid unless both
  /// this and [dashGap] are above `0`.
  final double dashLength;

  /// The space between the segments of a dashed bar.
  final double dashGap;

  /// One colour per tab, blended as the selection moves between them; it fills
  /// the bar in place of [color]. A [gradient] still paints over it.
  ///
  /// Needs [stretchAnimation] (`TabController.animation`) to know where the
  /// selection is, and has no effect without it. Tabs past the end of the list
  /// take its last colour.
  final List<Color>? tabColors;

  /// The narrowest a [widthFactor] bar gets; ignored without [widthFactor].
  final double? minWidth;

  /// The widest a [widthFactor] bar gets; ignored without [widthFactor]. An
  /// [elasticStretch] goes beyond it.
  final double? maxWidth;

  /// This indicator with the given fields replaced.
  ///
  /// Passing null keeps the current value, so this cannot clear [color] or
  /// [gradient]; build a new indicator for that.
  LineTabIndicator copyWith({
    Color? color,
    Gradient? gradient,
    double? strokeWidth,
    double? indicatorWidth,
    double? widthFactor,
    double? radius,
    AlignmentGeometry? alignment,
    EdgeInsetsGeometry? insets,
    List<BoxShadow>? shadows,
    double? elasticStretch,
    Animation<double>? stretchAnimation,
    Color? outlineColor,
    double? outlineWidth,
    bool? attached,
    Color? backgroundColor,
    double? backgroundRadius,
    EdgeInsetsGeometry? backgroundInsets,
    Color? trackColor,
    LineTabIndicatorShape? shape,
    double? dashLength,
    double? dashGap,
    List<Color>? tabColors,
    double? minWidth,
    double? maxWidth,
  }) {
    return LineTabIndicator(
      color: color ?? this.color,
      gradient: gradient ?? this.gradient,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      indicatorWidth: indicatorWidth ?? this.indicatorWidth,
      widthFactor: widthFactor ?? this.widthFactor,
      radius: radius ?? this.radius,
      alignment: alignment ?? this.alignment,
      insets: insets ?? this.insets,
      shadows: shadows ?? this.shadows,
      elasticStretch: elasticStretch ?? this.elasticStretch,
      stretchAnimation: stretchAnimation ?? this.stretchAnimation,
      outlineColor: outlineColor ?? this.outlineColor,
      outlineWidth: outlineWidth ?? this.outlineWidth,
      attached: attached ?? this.attached,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      backgroundRadius: backgroundRadius ?? this.backgroundRadius,
      backgroundInsets: backgroundInsets ?? this.backgroundInsets,
      trackColor: trackColor ?? this.trackColor,
      shape: shape ?? this.shape,
      dashLength: dashLength ?? this.dashLength,
      dashGap: dashGap ?? this.dashGap,
      tabColors: tabColors ?? this.tabColors,
      minWidth: minWidth ?? this.minWidth,
      maxWidth: maxWidth ?? this.maxWidth,
    );
  }

  /// Linearly interpolates between two indicators.
  ///
  /// A null argument is treated as an indicator of the same shape faded out,
  /// so a fade in or out is what you get when only one side is given.
  static LineTabIndicator? lerp(
    LineTabIndicator? a,
    LineTabIndicator? b,
    double t,
  ) {
    if (identical(a, b)) return a;
    if (a == null) return b?._scaled(t);
    if (b == null) return a._scaled(1.0 - t);
    return LineTabIndicator(
      color: Color.lerp(a.color, b.color, t)!,
      gradient: _lerpGradient(a, b, t),
      // An overshooting curve (`elasticOut`, `easeOutBack`) drives `t` outside
      // 0..1, and a sum that lands below zero would trip the constructor's
      // non-negative asserts.
      strokeWidth: _lerpNonNegative(a.strokeWidth, b.strokeWidth, t),
      indicatorWidth: _lerpNonNegative(a.indicatorWidth, b.indicatorWidth, t),
      widthFactor: _lerpWidthFactor(a.widthFactor, b.widthFactor, t),
      radius: _lerpNonNegative(a.radius, b.radius, t),
      alignment: AlignmentGeometry.lerp(a.alignment, b.alignment, t)!,
      insets: EdgeInsetsGeometry.lerp(a.insets, b.insets, t)!,
      shadows: BoxShadow.lerpList(a.shadows, b.shadows, t)!,
      elasticStretch: _lerpNonNegative(a.elasticStretch, b.elasticStretch, t),
      stretchAnimation: a.stretchAnimation ?? b.stretchAnimation,
      outlineColor: Color.lerp(a.outlineColor, b.outlineColor, t),
      outlineWidth: _lerpNonNegative(a.outlineWidth, b.outlineWidth, t),
      attached: t < 0.5 ? a.attached : b.attached,
      backgroundColor: Color.lerp(a.backgroundColor, b.backgroundColor, t),
      backgroundRadius: _lerpNonNegative(
        a.backgroundRadius,
        b.backgroundRadius,
        t,
      ),
      backgroundInsets: EdgeInsetsGeometry.lerp(
        a.backgroundInsets,
        b.backgroundInsets,
        t,
      )!,
      trackColor: Color.lerp(a.trackColor, b.trackColor, t),
      shape: t < 0.5 ? a.shape : b.shape,
      dashLength: _lerpNonNegative(a.dashLength, b.dashLength, t),
      dashGap: _lerpNonNegative(a.dashGap, b.dashGap, t),
      tabColors: t < 0.5 ? a.tabColors : b.tabColors,
      // Switched, not blended: blending each end apart could cross them.
      minWidth: t < 0.5 ? a.minWidth : b.minWidth,
      maxWidth: t < 0.5 ? a.maxWidth : b.maxWidth,
    );
  }

  /// A flat side of a gradient lerp stands in as a one-colour gradient of the
  /// other's shape; `Gradient.lerp` against null would fade out, then pop.
  static Gradient? _lerpGradient(
    LineTabIndicator a,
    LineTabIndicator b,
    double t,
  ) {
    final Gradient? from = a.gradient;
    final Gradient? to = b.gradient;
    if ((from == null) == (to == null)) return Gradient.lerp(from, to, t);
    if (t == 0) return from;
    if (t == 1) return to;
    return Gradient.lerp(
      from ?? _solid(to!, a.color),
      to ?? _solid(from!, b.color),
      t,
    );
  }

  static Gradient _solid(Gradient like, Color color) {
    final List<Color> colors = List<Color>.filled(like.colors.length, color);
    return switch (like) {
      LinearGradient() => LinearGradient(
        begin: like.begin,
        end: like.end,
        colors: colors,
        stops: like.stops,
        tileMode: like.tileMode,
        transform: like.transform,
      ),
      RadialGradient() => RadialGradient(
        center: like.center,
        radius: like.radius,
        focal: like.focal,
        focalRadius: like.focalRadius,
        colors: colors,
        stops: like.stops,
        tileMode: like.tileMode,
        transform: like.transform,
      ),
      SweepGradient() => SweepGradient(
        center: like.center,
        startAngle: like.startAngle,
        endAngle: like.endAngle,
        colors: colors,
        stops: like.stops,
        tileMode: like.tileMode,
        transform: like.transform,
      ),
      _ => LinearGradient(colors: colors, stops: like.stops),
    };
  }

  /// A factor lerps only while both sides have one; a side without it is
  /// absolute, and the bar then follows [indicatorWidth] alone.
  static double? _lerpWidthFactor(double? a, double? b, double t) =>
      a == null || b == null ? (t < 0.5 ? a : b) : _lerpNonNegative(a, b, t);

  static double _lerpNonNegative(double a, double b, double t) =>
      math.max(0.0, lerpDouble(a, b, t)!);

  /// This indicator with its fill scaled towards transparent.
  ///
  /// `1.0` leaves it as it is, `0.0` makes it invisible; the shape does not
  /// move, which is what makes a null side of [lerp] a plain fade.
  LineTabIndicator _scaled(double factor) {
    return copyWith(
      color: Color.lerp(null, color, factor),
      gradient: gradient?.scale(factor),
      outlineColor: outlineColor == null
          ? null
          : Color.lerp(null, outlineColor, factor),
      backgroundColor: backgroundColor == null
          ? null
          : Color.lerp(null, backgroundColor, factor),
      trackColor: trackColor == null
          ? null
          : Color.lerp(null, trackColor, factor),
      tabColors: tabColors == null
          ? null
          : <Color>[
              for (final Color c in tabColors!) Color.lerp(null, c, factor)!,
            ],
      // `BoxShadow.scale` scales the geometry; a fade scales the colour.
      shadows: <BoxShadow>[
        for (final BoxShadow s in shadows)
          BoxShadow(
            color: Color.lerp(null, s.color, factor)!,
            offset: s.offset,
            blurRadius: s.blurRadius,
            spreadRadius: s.spreadRadius,
            blurStyle: s.blurStyle,
          ),
      ],
    );
  }

  @override
  Decoration? lerpFrom(Decoration? a, double t) {
    if (a is LineTabIndicator?) return LineTabIndicator.lerp(a, this, t);
    return super.lerpFrom(a, t);
  }

  @override
  Decoration? lerpTo(Decoration? b, double t) {
    if (b is LineTabIndicator?) return LineTabIndicator.lerp(this, b, t);
    return super.lerpTo(b, t);
  }

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) {
    return _LineTabIndicatorPainter(this);
  }

  @override
  Path getClipPath(Rect rect, TextDirection textDirection) =>
      _pathFor(_rrectFor(rect, textDirection), textDirection);

  /// A hit lands only on the bar, not on the whole rect it was laid out in.
  @override
  bool hitTest(Size size, Offset position, {TextDirection? textDirection}) =>
      shape == LineTabIndicatorShape.bar
      ? _rrectFor(Offset.zero & size, textDirection).contains(position)
      : getClipPath(
          Offset.zero & size,
          textDirection ?? TextDirection.ltr,
        ).contains(position);

  /// The outline of [bar] in the current [shape].
  Path _pathFor(RRect bar, TextDirection? textDirection) {
    if (shape == LineTabIndicatorShape.bar) return Path()..addRRect(bar);
    final Rect r = bar.outerRect;
    final bool down =
        alignment.resolve(textDirection ?? TextDirection.ltr).y < 0;
    final double base = down ? r.top : r.bottom;
    return Path()
      ..moveTo(r.left, base)
      ..lineTo(r.center.dx, down ? r.bottom : r.top)
      ..lineTo(r.right, base)
      ..close();
  }

  /// [bar] cut into dashes from its left end, or [bar] alone when solid.
  List<RRect> _segments(RRect bar) {
    if (dashLength <= 0 || dashGap <= 0) return <RRect>[bar];
    return <RRect>[
      for (double x = bar.left; x < bar.right; x += dashLength + dashGap)
        RRect.fromLTRBAndCorners(
          x,
          bar.top,
          math.min(x + dashLength, bar.right),
          bar.bottom,
          topLeft: bar.tlRadius,
          topRight: bar.trRadius,
          bottomLeft: bar.blRadius,
          bottomRight: bar.brRadius,
        ),
    ];
  }

  /// The [tabColors] blend for where [stretchAnimation] is, or null.
  Color? get _tabColor {
    final List<Color>? colors = tabColors;
    final double? value = stretchAnimation?.value;
    if (colors == null || colors.isEmpty || value == null) return null;
    final double at = value.clamp(0.0, colors.length - 1.0);
    return Color.lerp(
      colors[at.floor()],
      colors[at.ceil()],
      at - at.floorToDouble(),
    );
  }

  /// The bar [alignment] and [insets] put inside [rect].
  ///
  /// [textDirection] resolves both; it only matters for the directional forms
  /// of either, and falls back to [TextDirection.ltr] when a caller has none
  /// to give.
  RRect _rrectFor(
    Rect rect,
    TextDirection? textDirection, {
    bool fullWidth = false,
  }) {
    final TextDirection direction = textDirection ?? TextDirection.ltr;
    final Rect bar = alignment
        .resolve(direction)
        .inscribe(
          Size(
            fullWidth
                ? insets.resolve(direction).deflateRect(rect).width
                : widthFactor == null
                ? indicatorWidth
                : math.min(
                    math.max(rect.width * widthFactor!, minWidth ?? 0),
                    maxWidth ?? double.infinity,
                  ),
            strokeWidth,
          ),
          insets.resolve(direction).deflateRect(rect),
        );
    final Radius corner = Radius.circular(radius.clamp(0.0, strokeWidth / 2));
    final double y = alignment.resolve(direction).y;
    // Square the corners that sit on the tab's edge; none when centred.
    final Radius top = attached && y < 0 ? Radius.zero : corner;
    final Radius bottom = attached && y > 0 ? Radius.zero : corner;
    return RRect.fromRectAndCorners(
      bar,
      topLeft: top,
      topRight: top,
      bottomLeft: bottom,
      bottomRight: bottom,
    );
  }

  /// [bar] widened about its centre by the current stretch, or [bar] itself
  /// when there is nothing to stretch.
  RRect _stretched(RRect bar) {
    final Animation<double>? animation = stretchAnimation;
    if (animation == null || elasticStretch == 0) return bar;
    final double value = animation.value;
    final double phase = value - value.floorToDouble();
    final double extra =
        bar.width * elasticStretch * math.sin(math.pi * phase) / 2;
    return RRect.fromLTRBAndCorners(
      bar.left - extra,
      bar.top,
      bar.right + extra,
      bar.bottom,
      topLeft: bar.tlRadius,
      topRight: bar.trRadius,
      bottomLeft: bar.blRadius,
      bottomRight: bar.brRadius,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LineTabIndicator &&
        other.color == color &&
        other.gradient == gradient &&
        other.strokeWidth == strokeWidth &&
        other.indicatorWidth == indicatorWidth &&
        other.widthFactor == widthFactor &&
        other.radius == radius &&
        other.alignment == alignment &&
        other.insets == insets &&
        listEquals(other.shadows, shadows) &&
        other.elasticStretch == elasticStretch &&
        other.stretchAnimation == stretchAnimation &&
        other.outlineColor == outlineColor &&
        other.outlineWidth == outlineWidth &&
        other.attached == attached &&
        other.backgroundColor == backgroundColor &&
        other.backgroundRadius == backgroundRadius &&
        other.backgroundInsets == backgroundInsets &&
        other.trackColor == trackColor &&
        other.shape == shape &&
        other.dashLength == dashLength &&
        other.dashGap == dashGap &&
        listEquals(other.tabColors, tabColors) &&
        other.minWidth == minWidth &&
        other.maxWidth == maxWidth;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
    color,
    gradient,
    strokeWidth,
    indicatorWidth,
    widthFactor,
    radius,
    alignment,
    insets,
    Object.hashAll(shadows),
    elasticStretch,
    stretchAnimation,
    outlineColor,
    outlineWidth,
    attached,
    backgroundColor,
    backgroundRadius,
    backgroundInsets,
    trackColor,
    shape,
    dashLength,
    dashGap,
    tabColors == null ? null : Object.hashAll(tabColors!),
    minWidth,
    maxWidth,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('color', color))
      ..add(
        DiagnosticsProperty<Gradient>('gradient', gradient, defaultValue: null),
      )
      ..add(DoubleProperty('strokeWidth', strokeWidth, defaultValue: 3.0))
      ..add(
        DoubleProperty('indicatorWidth', indicatorWidth, defaultValue: 50.0),
      )
      ..add(DoubleProperty('widthFactor', widthFactor, defaultValue: null))
      ..add(DoubleProperty('radius', radius, defaultValue: 0.0))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: Alignment.bottomCenter,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'insets',
          insets,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(IterableProperty<BoxShadow>('shadows', shadows, ifEmpty: null))
      ..add(DoubleProperty('elasticStretch', elasticStretch, defaultValue: 0.0))
      ..add(ColorProperty('outlineColor', outlineColor, defaultValue: null))
      ..add(DoubleProperty('outlineWidth', outlineWidth, defaultValue: 0.0))
      ..add(FlagProperty('attached', value: attached, ifTrue: 'attached'))
      ..add(
        ColorProperty('backgroundColor', backgroundColor, defaultValue: null),
      )
      ..add(
        DoubleProperty('backgroundRadius', backgroundRadius, defaultValue: 0.0),
      )
      ..add(
        EnumProperty<LineTabIndicatorShape>(
          'shape',
          shape,
          defaultValue: LineTabIndicatorShape.bar,
        ),
      )
      ..add(DoubleProperty('dashLength', dashLength, defaultValue: 0.0))
      ..add(DoubleProperty('dashGap', dashGap, defaultValue: 0.0))
      ..add(IterableProperty<Color>('tabColors', tabColors, defaultValue: null))
      ..add(DoubleProperty('minWidth', minWidth, defaultValue: null))
      ..add(DoubleProperty('maxWidth', maxWidth, defaultValue: null));
  }
}

class _LineTabIndicatorPainter extends BoxPainter {
  _LineTabIndicatorPainter(this.decoration)
    : _outlinePaint = _outlineFor(decoration),
      _trackPaint = decoration.trackColor == null
          ? null
          : (Paint()..color = decoration.trackColor!),
      _backgroundPaint = decoration.backgroundColor == null
          ? null
          : (Paint()..color = decoration.backgroundColor!);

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
  RRect? _bar;
  RRect? _track;

  final Paint? _outlinePaint;
  final Paint? _backgroundPaint;
  final Paint? _trackPaint;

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
    if (_bar == null || _barSize != size || _barDirection != direction) {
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

    if (_backgroundPaint != null) {
      final Rect tab = decoration.backgroundInsets
          .resolve(configuration.textDirection ?? TextDirection.ltr)
          .deflateRect(offset & size);
      final double r = decoration.backgroundRadius.clamp(
        0.0,
        math.min(tab.width, tab.height) / 2,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(tab, Radius.circular(r)),
        _backgroundPaint,
      );
    }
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
