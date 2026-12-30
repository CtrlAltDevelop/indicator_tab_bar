import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Reports horizontal flings over [sliver], to change tabs by swiping the body
/// of a vertical `CustomScrollView`, where a `TabBarView` cannot go.
///
/// ```dart
/// SliverSwipeDetector(
///   onNext: () => controller.animateTo(math.min(controller.index + 1, last)),
///   onPrevious: () => controller.animateTo(math.max(controller.index - 1, 0)),
///   sliver: SliverAnimatedSwitcher(child: body),
/// )
/// ```
///
/// [onNext] is a swipe towards the reading direction's start (right to left in
/// left-to-right text), [onPrevious] the other way. Only the area the sliver
/// paints responds, and a horizontally scrolling child keeps its own drags.
class SliverSwipeDetector extends StatefulWidget {
  /// Creates a swipe detector around [sliver].
  const SliverSwipeDetector({
    super.key,
    required this.sliver,
    this.onNext,
    this.onPrevious,
    this.minVelocity = 300,
    this.minDistance,
  }) : assert(minVelocity >= 0, 'minVelocity must not be negative'),
       assert(
         minDistance == null || minDistance > 0,
         'minDistance must be positive',
       );

  /// The sliver that can be swiped.
  final Widget sliver;

  /// Called for a swipe to the next tab.
  final VoidCallback? onNext;

  /// Called for a swipe to the previous tab.
  final VoidCallback? onPrevious;

  /// The slowest fling that counts, in logical pixels per second.
  final double minVelocity;

  /// When set, a drag this long counts even if it ends slower than
  /// [minVelocity]. Null, the default, counts flings only.
  final double? minDistance;

  @override
  State<SliverSwipeDetector> createState() => _SliverSwipeDetectorState();
}

class _SliverSwipeDetectorState extends State<SliverSwipeDetector> {
  late final HorizontalDragGestureRecognizer _drag =
      HorizontalDragGestureRecognizer(debugOwner: this)
        ..onStart = ((_) => _distance = 0)
        ..onUpdate = ((DragUpdateDetails details) =>
            _distance += details.primaryDelta ?? 0)
        ..onEnd = _onEnd;

  double _distance = 0;

  void _onEnd(DragEndDetails details) {
    double velocity = details.primaryVelocity ?? 0;
    if (velocity == 0 || velocity.abs() < widget.minVelocity) {
      final double? far = widget.minDistance;
      if (far == null || _distance.abs() < far) return;
      velocity = _distance;
    }
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    (velocity < 0 != rtl ? widget.onNext : widget.onPrevious)?.call();
  }

  // With nothing to call, stay out of the gesture arena so that a horizontal
  // scrollable or `PageView` around the sliver still gets its drags.
  bool get _listening => widget.onNext != null || widget.onPrevious != null;

  void _onPointerDown(PointerDownEvent event) {
    if (_listening) _drag.addPointer(event);
  }

  void _onPanZoomStart(PointerPanZoomStartEvent event) {
    if (_listening) _drag.addPointerPanZoom(event);
  }

  @override
  void dispose() {
    _drag.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _drag.gestureSettings = MediaQuery.maybeGestureSettingsOf(context);
    return _SliverPointerDown(
      onPointerDown: _onPointerDown,
      onPanZoomStart: _onPanZoomStart,
      sliver: widget.sliver,
    );
  }
}

class _SliverPointerDown extends SingleChildRenderObjectWidget {
  const _SliverPointerDown({
    required this.onPointerDown,
    required this.onPanZoomStart,
    required Widget sliver,
  }) : super(child: sliver);

  final void Function(PointerDownEvent event) onPointerDown;
  final void Function(PointerPanZoomStartEvent event) onPanZoomStart;

  @override
  _RenderSliverPointerDown createRenderObject(BuildContext context) =>
      _RenderSliverPointerDown(onPointerDown, onPanZoomStart);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSliverPointerDown object,
  ) => object
    ..onPointerDown = onPointerDown
    ..onPanZoomStart = onPanZoomStart;
}

class _RenderSliverPointerDown extends RenderProxySliver {
  _RenderSliverPointerDown(this.onPointerDown, this.onPanZoomStart);

  void Function(PointerDownEvent event) onPointerDown;
  void Function(PointerPanZoomStartEvent event) onPanZoomStart;

  @override
  bool hitTestSelf({
    required double mainAxisPosition,
    required double crossAxisPosition,
  }) => true;

  @override
  void handleEvent(PointerEvent event, SliverHitTestEntry entry) {
    if (event is PointerDownEvent) onPointerDown(event);
    // A trackpad swipe arrives as a pan-zoom, not as a pointer going down.
    if (event is PointerPanZoomStartEvent) onPanZoomStart(event);
  }
}
