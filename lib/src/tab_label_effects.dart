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

/// Builds anything from how selected tab [index] is: `proximity` is `1` on the
/// tab and falls to `0` a whole tab away.
///
/// For effects the other `TabLabel` widgets do not cover. It rebuilds only when
/// this tab's proximity changes, and [child] is passed through unrebuilt.
///
/// ```dart
/// TabLabelBuilder(
///   animation: controller.animation!,
///   index: i,
///   child: const Icon(Icons.star),
///   builder: (context, proximity, child) =>
///       Transform.translate(offset: Offset(0, -4 * proximity), child: child),
/// )
/// ```
class TabLabelBuilder extends StatelessWidget {
  /// Creates a builder for the tab at [index].
  const TabLabelBuilder({
    super.key,
    required this.animation,
    required this.index,
    required this.builder,
    this.child,
  });

  /// The fractional tab index, usually `TabController.animation`.
  final Animation<double> animation;

  /// The tab this wraps.
  final int index;

  /// Builds the label for a proximity between `0` and `1`.
  final ValueWidgetBuilder<double> builder;

  /// The part that does not depend on the proximity.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return _ProximityBuilder(
      animation: animation,
      index: index,
      builder: (double p) =>
          Builder(builder: (BuildContext c) => builder(c, p, child)),
    );
  }
}

/// Fades a tab's label from [unselectedOpacity] up to fully opaque as it is
/// selected, for content a colour cannot tint: images, flags, emoji.
///
/// The label stays in the semantics tree at any opacity.
class TabLabelOpacity extends StatelessWidget {
  /// Creates an opacity transition for the tab at [index].
  const TabLabelOpacity({
    super.key,
    required this.animation,
    required this.index,
    required this.child,
    this.unselectedOpacity = 0.5,
  }) : assert(
         unselectedOpacity >= 0 && unselectedOpacity <= 1,
         'unselectedOpacity must be between 0 and 1',
       );

  /// The fractional tab index, usually `TabController.animation`.
  final Animation<double> animation;

  /// The tab this wraps.
  final int index;

  /// The opacity while this tab is not selected.
  final double unselectedOpacity;

  /// The label.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return _ProximityBuilder(
      animation: animation,
      index: index,
      builder: (double p) => Opacity(
        opacity: unselectedOpacity + (1 - unselectedOpacity) * p,
        alwaysIncludeSemantics: true,
        child: child,
      ),
    );
  }
}

/// Cross-fades from [child] to [selectedChild] as the tab is selected, such as
/// an outlined icon into a filled one.
///
/// The tab is sized to the larger of the two, so it does not shift, and only the
/// more visible one is read by a screen reader.
class TabLabelCrossFade extends StatelessWidget {
  /// Creates a cross-fade for the tab at [index].
  const TabLabelCrossFade({
    super.key,
    required this.animation,
    required this.index,
    required this.child,
    required this.selectedChild,
  });

  /// The fractional tab index, usually `TabController.animation`.
  final Animation<double> animation;

  /// The tab this wraps.
  final int index;

  /// What shows while the tab is not selected.
  final Widget child;

  /// What shows while it is.
  final Widget selectedChild;

  @override
  Widget build(BuildContext context) {
    return _ProximityBuilder(
      animation: animation,
      index: index,
      builder: (double p) => Stack(
        alignment: Alignment.center,
        children: <Widget>[
          ExcludeSemantics(
            excluding: p >= 0.5,
            child: Opacity(
              opacity: 1 - p,
              alwaysIncludeSemantics: true,
              child: child,
            ),
          ),
          ExcludeSemantics(
            excluding: p < 0.5,
            child: Opacity(
              opacity: p,
              alwaysIncludeSemantics: true,
              child: selectedChild,
            ),
          ),
        ],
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
