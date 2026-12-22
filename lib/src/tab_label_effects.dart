import 'package:flutter/widgets.dart';

/// How selected tab [index] is when the tab controller's fractional position is
/// [value]: `1` on the tab, falling linearly to `0` a whole tab away.
double tabProximity(double value, int index) =>
    (1.0 - (value - index).abs()).clamp(0.0, 1.0);

/// Fades a tab's label and icon colour between [unselectedColor] and
/// [selectedColor] as the selection arrives and leaves.
///
/// Drive it with `TabController.animation`, so it follows swipes as well as
/// taps. Colours reach `Text` through `DefaultTextStyle` and `Icon` through
/// `IconTheme`.
class TabLabelColor extends StatelessWidget {
  /// Creates a colour transition for the tab at [index].
  const TabLabelColor({
    super.key,
    required this.animation,
    required this.index,
    required this.selectedColor,
    required this.unselectedColor,
    required this.child,
  });

  /// The fractional tab index, usually `TabController.animation`.
  final Animation<double> animation;

  /// The tab this wraps.
  final int index;

  /// The colour while this tab is selected.
  final Color selectedColor;

  /// The colour while it is not.
  final Color unselectedColor;

  /// The label or icon.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return _ProximityBuilder(
      animation: animation,
      index: index,
      builder: (double p) {
        final Color color = Color.lerp(unselectedColor, selectedColor, p)!;
        return DefaultTextStyle.merge(
          style: TextStyle(color: color),
          child: IconTheme.merge(
            data: IconThemeData(color: color),
            child: child,
          ),
        );
      },
    );
  }
}

/// Scales a tab's label from 1 up to [selectedScale] as it is selected.
///
/// Drive it with `TabController.animation`. Scaling is a paint transform, so
/// the tab does not change size or push its neighbours.
class TabLabelScale extends StatelessWidget {
  /// Creates a scale transition for the tab at [index].
  const TabLabelScale({
    super.key,
    required this.animation,
    required this.index,
    required this.child,
    this.selectedScale = 1.15,
  }) : assert(selectedScale > 0, 'selectedScale must be positive');

  /// The fractional tab index, usually `TabController.animation`.
  final Animation<double> animation;

  /// The tab this wraps.
  final int index;

  /// The scale while this tab is selected; unselected tabs are at 1.
  final double selectedScale;

  /// The label or icon.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return _ProximityBuilder(
      animation: animation,
      index: index,
      builder: (double p) =>
          Transform.scale(scale: 1.0 + (selectedScale - 1.0) * p, child: child),
    );
  }
}

/// Thickens a tab's label from [unselectedWeight] to [selectedWeight] as it is
/// selected.
///
/// Drive it with `TabController.animation`. Weight changes the label's width,
/// so in a scrollable bar the neighbouring tabs shift slightly.
class TabLabelWeight extends StatelessWidget {
  /// Creates a font weight transition for the tab at [index].
  const TabLabelWeight({
    super.key,
    required this.animation,
    required this.index,
    required this.child,
    this.selectedWeight = FontWeight.w700,
    this.unselectedWeight = FontWeight.w400,
  });

  /// The fractional tab index, usually `TabController.animation`.
  final Animation<double> animation;

  /// The tab this wraps.
  final int index;

  /// The weight while this tab is selected.
  final FontWeight selectedWeight;

  /// The weight while it is not.
  final FontWeight unselectedWeight;

  /// The label.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return _ProximityBuilder(
      animation: animation,
      index: index,
      builder: (double p) => DefaultTextStyle.merge(
        style: TextStyle(
          fontWeight: FontWeight.lerp(unselectedWeight, selectedWeight, p),
        ),
        child: child,
      ),
    );
  }
}

/// Rebuilds only when tab [index]'s [tabProximity] changes, so the tabs away
/// from a moving selection sit still.
class _ProximityBuilder extends StatefulWidget {
  const _ProximityBuilder({
    required this.animation,
    required this.index,
    required this.builder,
  });

  final Animation<double> animation;
  final int index;
  final Widget Function(double proximity) builder;

  @override
  State<_ProximityBuilder> createState() => _ProximityBuilderState();
}

class _ProximityBuilderState extends State<_ProximityBuilder> {
  late double _proximity;

  double get _current => tabProximity(widget.animation.value, widget.index);

  @override
  void initState() {
    super.initState();
    _proximity = _current;
    widget.animation.addListener(_onTick);
  }

  @override
  void didUpdateWidget(_ProximityBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation) {
      oldWidget.animation.removeListener(_onTick);
      widget.animation.addListener(_onTick);
    }
    _proximity = _current;
  }

  @override
  void dispose() {
    widget.animation.removeListener(_onTick);
    super.dispose();
  }

  void _onTick() {
    final double next = _current;
    if (next != _proximity) setState(() => _proximity = next);
  }

  @override
  Widget build(BuildContext context) => widget.builder(_proximity);
}
