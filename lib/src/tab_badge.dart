import 'package:flutter/widgets.dart';

/// The corner of the child a [TabBadge] hangs over; `start` and `end` follow
/// the reading direction.
enum TabBadgePosition {
  /// Above the trailing corner.
  topEnd,

  /// Above the leading corner.
  topStart,

  /// Below the trailing corner.
  bottomEnd,

  /// Below the leading corner.
  bottomStart,
}

/// Overlays a small badge on a corner of [child], by default the top-trailing
/// one, for a tab's label or icon: a count, a short text, or a bare dot.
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
    this.label,
    this.position = TabBadgePosition.topEnd,
    this.offset = Offset.zero,
    this.duration = Duration.zero,
    this.border = BorderSide.none,
    this.semanticLabel,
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

  /// Text to show instead of a number, such as `NEW`. Null or empty shows
  /// none; [dot] takes precedence over it, and it over [count].
  final String? label;

  /// The corner the badge hangs over.
  final TabBadgePosition position;

  /// Moves the badge from [position]: positive `dx` towards the trailing side,
  /// positive `dy` down.
  final Offset offset;

  /// How long the badge takes to appear, disappear or change. Zero, the
  /// default, swaps it at once, as do reduced-motion settings.
  final Duration duration;

  /// A ring around the badge or dot, to set it apart from the icon under it.
  final BorderSide border;

  /// What a screen reader says for the badge, in place of `N new`, `new` or
  /// the [label]; use it to localize, such as `'3 unread messages'`.
  final String? semanticLabel;

  /// Key of the dot, for tests to find.
  @visibleForTesting
  static const Key dotKey = ValueKey<String>('tab_badge_dot');

  static const double _dotSize = 8;

  @override
  Widget build(BuildContext context) {
    final int? n = count;
    final String? text = dot
        ? null
        : label?.isNotEmpty ?? false
        ? label
        : n != null && n > 0
        ? (n > maxCount ? '$maxCount+' : '$n')
        : null;
    final bool visible = dot || text != null;
    final bool animated = duration > Duration.zero;
    final BoxBorder? ring = border.style == BorderStyle.none
        ? null
        : Border.fromBorderSide(border);
    final Widget badge = !visible
        ? const SizedBox.shrink()
        : text != null
        ? Semantics(
            key: ValueKey<String>(text),
            label: semanticLabel ?? (text == label ? text : '$n new'),
            excludeSemantics: true,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                border: ring,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                child: Text(
                  text,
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
            label: semanticLabel ?? 'new',
            excludeSemantics: true,
            child: DecoratedBox(
              key: dotKey,
              decoration: BoxDecoration(
                color: color,
                border: ring,
                shape: BoxShape.circle,
              ),
              child: const SizedBox.square(dimension: _dotSize),
            ),
          );

    final bool top =
        position == TabBadgePosition.topEnd ||
        position == TabBadgePosition.topStart;
    final bool end =
        position == TabBadgePosition.topEnd ||
        position == TabBadgePosition.bottomEnd;
    final double side = text != null ? -10 : -6;

    // The stack stays even with no badge, so that one appearing does not
    // rebuild [child] from scratch; passthrough keeps the child's constraints.
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: <Widget>[
        child,
        if (visible || animated)
          PositionedDirectional(
            top: top ? -4 + offset.dy : null,
            bottom: top ? null : -4 - offset.dy,
            end: end ? side - offset.dx : null,
            start: end ? null : side + offset.dx,
            child: animated
                ? AnimatedSwitcher(
                    duration:
                        MediaQuery.maybeDisableAnimationsOf(context) ?? false
                        ? Duration.zero
                        : duration,
                    transitionBuilder: (Widget child, Animation<double> a) =>
                        FadeTransition(
                          opacity: a,
                          child: ScaleTransition(scale: a, child: child),
                        ),
                    child: badge,
                  )
                : badge,
          ),
      ],
    );
  }
}
