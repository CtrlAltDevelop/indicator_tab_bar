import 'package:flutter/widgets.dart';

/// Overlays a small badge on the top-trailing corner of [child], for a tab's
/// label or icon: a count, or a bare dot.
///
/// ```dart
/// Tab(child: TabBadge(count: unread, child: const Text('Inbox')))
/// ```
///
/// A null or zero [count] shows no badge, so it can be fed straight from state.
/// A [count] above [maxCount] reads `99+`. [dot] shows a dot instead of a
/// number, for "something new" with nothing to count. The badge hangs over the
/// edge of [child] without changing its size, so the tab does not shift when it
/// appears.
class TabBadge extends StatelessWidget {
  /// Creates a badge over [child].
  const TabBadge({
    super.key,
    required this.child,
    this.count,
    this.dot = false,
    this.maxCount = 99,
    this.color = const Color(0xFFE53935),
    this.textColor = const Color(0xFFFFFFFF),
  }) : assert(maxCount > 0, 'maxCount must be positive');

  /// What the badge sits on.
  final Widget child;

  /// The number to show; null or `0` shows nothing unless [dot] is set.
  final int? count;

  /// Shows a dot with no number, whatever [count] is.
  final bool dot;

  /// The largest number shown as is; above it the badge reads `<maxCount>+`.
  final int maxCount;

  /// The badge's fill.
  final Color color;

  /// The colour of the number.
  final Color textColor;

  /// Key of the dot, for tests to find.
  @visibleForTesting
  static const Key dotKey = ValueKey<String>('tab_badge_dot');

  static const double _dotSize = 8;

  @override
  Widget build(BuildContext context) {
    final int? n = count;
    final bool showCount = !dot && n != null && n > 0;
    if (!dot && !showCount) return child;

    final Widget badge = showCount
        ? Semantics(
            label: '$n new',
            excludeSemantics: true,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                child: Text(
                  n > maxCount ? '$maxCount+' : '$n',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 10,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          )
        : Semantics(
            label: 'new',
            excludeSemantics: true,
            child: DecoratedBox(
              key: dotKey,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: const SizedBox.square(dimension: _dotSize),
            ),
          );

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        child,
        PositionedDirectional(top: -4, end: showCount ? -10 : -6, child: badge),
      ],
    );
  }
}
