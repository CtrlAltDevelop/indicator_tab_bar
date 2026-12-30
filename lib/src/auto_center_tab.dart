import 'package:flutter/widgets.dart';

/// Wraps a tab of a scrollable `TabBar` so the bar scrolls to put it in the
/// middle whenever it becomes the selected one.
///
/// `TabBar` only scrolls a selected tab into view; a tab near the end stays near
/// the edge. Wrap every tab with its own [index]:
///
/// ```dart
/// TabBar(
///   controller: controller,
///   isScrollable: true,
///   tabs: [
///     for (final (i, label) in labels.indexed)
///       AutoCenterTab(
///         animation: controller.animation!,
///         index: i,
///         child: Tab(text: label),
///       ),
///   ],
/// )
/// ```
///
/// Under reduced-motion settings the bar jumps there without animating.
///
/// The bar cannot scroll past its ends, so the first and last tabs settle as
/// near the middle as the content allows.
class AutoCenterTab extends StatefulWidget {
  /// Creates a tab that centres itself when [animation] settles nearest [index].
  const AutoCenterTab({
    super.key,
    required this.animation,
    required this.index,
    required this.child,
    this.duration = const Duration(milliseconds: 300),
    this.curve = Curves.easeOut,
    this.alignment = 0.5,
  }) : assert(
         alignment >= 0 && alignment <= 1,
         'alignment must be between 0 and 1',
       );

  /// The fractional selected index: `TabController.animation`.
  ///
  /// Its value rounds to the selected tab, so a swipe re-centres as soon as it
  /// passes the half way point, as `TabBar`'s own indicator does.
  final Animation<double> animation;

  /// This tab's position in the bar.
  final int index;

  /// The tab itself.
  final Widget child;

  /// How long the scroll takes.
  final Duration duration;

  /// The scroll's curve.
  final Curve curve;

  /// Where in the bar the selected tab settles: `0` at the leading edge,
  /// `0.5`, the default, in the middle, `1` at the trailing edge.
  final double alignment;

  @override
  State<AutoCenterTab> createState() => _AutoCenterTabState();
}

class _AutoCenterTabState extends State<AutoCenterTab> {
  late bool _selected;

  bool get _isSelected => widget.animation.value.round() == widget.index;

  @override
  void initState() {
    super.initState();
    _selected = _isSelected;
    widget.animation.addListener(_onChange);
    if (_selected) _centerAfterLayout(Duration.zero);
  }

  @override
  void didUpdateWidget(AutoCenterTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool moved = oldWidget.animation != widget.animation;
    if (moved) {
      oldWidget.animation.removeListener(_onChange);
      widget.animation.addListener(_onChange);
    }
    final bool realigned = oldWidget.alignment != widget.alignment;
    if (!moved && !realigned && oldWidget.index == widget.index) return;
    final bool was = _selected;
    _selected = _isSelected;
    if (_selected && (!was || realigned)) _centerAfterLayout(widget.duration);
  }

  @override
  void dispose() {
    widget.animation.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    final bool selected = _isSelected;
    if (selected == _selected) return;
    _selected = selected;
    if (selected) _center(widget.duration);
  }

  void _centerAfterLayout(Duration duration) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _selected) _center(duration);
    });
  }

  /// Scrolls the tab bar alone: `Scrollable.ensureVisible` would move every
  /// scrolling ancestor, the page under the bar included.
  void _center(Duration duration) {
    final ScrollableState? scrollable = Scrollable.maybeOf(context);
    final RenderObject? tab = context.findRenderObject();
    if (scrollable == null || tab == null) return;
    if (axisDirectionToAxis(scrollable.axisDirection) != Axis.horizontal) {
      return;
    }
    scrollable.position.ensureVisible(
      tab,
      alignment: widget.alignment,
      duration: MediaQuery.maybeDisableAnimationsOf(context) ?? false
          ? Duration.zero
          : duration,
      curve: widget.curve,
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
