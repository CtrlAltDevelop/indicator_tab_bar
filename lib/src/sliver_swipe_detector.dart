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
  }) : assert(minVelocity >= 0, 'minVelocity must not be negative');

  /// The sliver that can be swiped.
  final Widget sliver;

  /// Called for a swipe to the next tab.
  final VoidCallback? onNext;

  /// Called for a swipe to the previous tab.
  final VoidCallback? onPrevious;

  /// The slowest fling that counts, in logical pixels per second.
  final double minVelocity;

  @override
  State<SliverSwipeDetector> createState() => _SliverSwipeDetectorState();
}

class _SliverSwipeDetectorState extends State<SliverSwipeDetector> {
  late final HorizontalDragGestureRecognizer _drag =
      HorizontalDragGestureRecognizer(debugOwner: this)..onEnd = _onEnd;

  void _onEnd(DragEndDetails details) {
    final double velocity = details.primaryVelocity ?? 0;
    if (velocity == 0 || velocity.abs() < widget.minVelocity) return;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    (velocity < 0 != rtl ? widget.onNext : widget.onPrevious)?.call();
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
      onPointerDown: _drag.addPointer,
      sliver: widget.sliver,
    );
  }
}

class _SliverPointerDown extends SingleChildRenderObjectWidget {
  const _SliverPointerDown({
    required this.onPointerDown,
    required Widget sliver,
  }) : super(child: sliver);

  final void Function(PointerDownEvent event) onPointerDown;

  @override
  _RenderSliverPointerDown createRenderObject(BuildContext context) =>
      _RenderSliverPointerDown(onPointerDown);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSliverPointerDown object,
  ) => object.onPointerDown = onPointerDown;
}

class _RenderSliverPointerDown extends RenderProxySliver {
  _RenderSliverPointerDown(this.onPointerDown);

  void Function(PointerDownEvent event) onPointerDown;

  @override
  bool hitTestSelf({
    required double mainAxisPosition,
    required double crossAxisPosition,
  }) => true;

  @override
  void handleEvent(PointerEvent event, SliverHitTestEntry entry) {
    if (event is PointerDownEvent) onPointerDown(event);
  }
}
