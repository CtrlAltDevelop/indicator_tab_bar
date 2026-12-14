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
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (BuildContext context, Widget? child) {
        final Color color = Color.lerp(
          unselectedColor,
          selectedColor,
          tabProximity(animation.value, index),
        )!;
        return DefaultTextStyle.merge(
          style: TextStyle(color: color),
          child: IconTheme.merge(
            data: IconThemeData(color: color),
            child: child!,
          ),
        );
      },
    );
  }
}
