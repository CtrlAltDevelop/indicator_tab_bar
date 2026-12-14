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
  });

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

  @override
  State<AutoCenterTab> createState() => _AutoCenterTabState();
}

class _AutoCenterTabState extends State<AutoCenterTab> {
  late bool _selected = _isSelected;

  bool get _isSelected => widget.animation.value.round() == widget.index;

  @override
  void initState() {
    super.initState();
    widget.animation.addListener(_onChange);
  }

  @override
  void didUpdateWidget(AutoCenterTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation) {
      oldWidget.animation.removeListener(_onChange);
      widget.animation.addListener(_onChange);
    }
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
    if (!selected) return;
    Scrollable.ensureVisible(
      context,
      alignment: 0.5,
      duration: widget.duration,
      curve: widget.curve,
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
