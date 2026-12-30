import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'sliver_animated_switcher.dart';

/// Shows one of several slivers and keeps the state of the ones already seen,
/// an `IndexedStack` for the body of a `CustomScrollView`.
///
/// Where [SliverAnimatedSwitcher] throws the outgoing sliver away, this keeps
/// it: a tab's text fields and loaded data survive a visit to another tab. A
/// tab is built the first time it is shown; hidden ones are not laid out, take
/// no space, paint nothing, cannot take focus and have their tickers stopped.
///
/// ```dart
/// SliverTabStack(
///   index: controller.index,
///   itemCount: 3,
///   itemBuilder: (context, index) => RowsSliver(index),
/// )
/// ```
///
/// The scroll offset belongs to the scroll view, not to a tab; pair this with
/// `TabScrollMemory` to restore it. A lazy list shown at another offset drops
/// the rows that scroll out of range, as it always does (and `TabScrollMemory`
/// restores a frame after the switch), so give rows that must keep their state
/// an `AutomaticKeepAliveClientMixin`.
class SliverTabStack extends StatefulWidget {
  /// Creates a stack showing the sliver at [index].
  const SliverTabStack({
    super.key,
    required this.index,
    required this.itemCount,
    required this.itemBuilder,
  }) : assert(itemCount > 0, 'itemCount must be positive'),
       assert(index >= 0 && index < itemCount, 'index is out of range');

  /// The sliver shown.
  final int index;

  /// How many slivers there are.
  final int itemCount;

  /// Builds the sliver for a tab; it must return a sliver.
  final IndexedWidgetBuilder itemBuilder;

  @override
  State<SliverTabStack> createState() => _SliverTabStackState();
}

class _SliverTabStackState extends State<SliverTabStack> {
  final Set<int> _visited = <int>{};

  @override
  Widget build(BuildContext context) {
    _visited
      ..removeWhere((int i) => i >= widget.itemCount)
      ..add(widget.index);
    return SliverMainAxisGroup(
      slivers: <Widget>[
        for (int i = 0; i < widget.itemCount; i++)
          _StackEntry(
            key: ValueKey<int>(i),
            active: i == widget.index,
            sliver: ExcludeFocus(
              excluding: i != widget.index,
              child: TickerMode(
                enabled: i == widget.index,
                child: _visited.contains(i)
                    ? Builder(
                        builder: (BuildContext context) =>
                            widget.itemBuilder(context, i),
                      )
                    : const SliverToBoxAdapter(),
              ),
            ),
          ),
      ],
    );
  }
}

/// Like `SliverOffstage`, but a hidden sliver is not laid out. `SliverOffstage`
/// lays it out with the shown tab's scroll offset, so a hidden lazy list would
/// build and drop rows as another tab scrolls.
class _StackEntry extends SingleChildRenderObjectWidget {
  const _StackEntry({super.key, required this.active, required Widget sliver})
    : super(child: sliver);

  final bool active;

  @override
  SingleChildRenderObjectElement createElement() => _StackEntryElement(this);

  @override
  _RenderStackEntry createRenderObject(BuildContext context) =>
      _RenderStackEntry(active);

  @override
  void updateRenderObject(BuildContext context, _RenderStackEntry object) =>
      object.active = active;
}

class _StackEntryElement extends SingleChildRenderObjectElement {
  _StackEntryElement(_StackEntry super.widget);

  @override
  void debugVisitOnstageChildren(ElementVisitor visitor) {
    if ((widget as _StackEntry).active) {
      super.debugVisitOnstageChildren(visitor);
    }
  }
}

class _RenderStackEntry extends RenderProxySliver {
  _RenderStackEntry(this._active);

  bool _active;
  set active(bool value) {
    if (value == _active) return;
    _active = value;
    markNeedsLayout();
    markNeedsSemanticsUpdate();
  }

  @override
  void performLayout() {
    if (_active) {
      super.performLayout();
    } else {
      geometry = SliverGeometry.zero;
    }
  }

  @override
  bool hitTest(
    SliverHitTestResult result, {
    required double mainAxisPosition,
    required double crossAxisPosition,
  }) =>
      _active &&
      super.hitTest(
        result,
        mainAxisPosition: mainAxisPosition,
        crossAxisPosition: crossAxisPosition,
      );

  @override
  bool paintsChild(RenderObject child) => _active;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_active) super.paint(context, offset);
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    if (_active) super.visitChildrenForSemantics(visitor);
  }
}
