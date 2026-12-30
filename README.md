# indicator_tab_bar

<p align="center">
  <a href="https://ctrlaltdev.me/indicator_tab_bar/">
    <img src="https://img.shields.io/badge/%E2%96%B6_LIVE_DEMO-Try_it_in_your_browser-0175C2?style=for-the-badge&logo=flutter&logoColor=white&labelColor=0F172A" alt="Live demo: try it in your browser" height="44">
  </a>
</p>

[![pub package](https://img.shields.io/pub/v/indicator_tab_bar.svg)](https://pub.dev/packages/indicator_tab_bar)
[![pub points](https://img.shields.io/pub/points/indicator_tab_bar)](https://pub.dev/packages/indicator_tab_bar/score)
[![pub likes](https://img.shields.io/pub/likes/indicator_tab_bar)](https://pub.dev/packages/indicator_tab_bar/score)
[![CI](https://github.com/CtrlAltDevelop/indicator_tab_bar/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/CtrlAltDevelop/indicator_tab_bar/actions/workflows/ci.yml?query=branch%3Amain)
[![license: BSD-3-Clause](https://img.shields.io/badge/license-BSD--3--Clause-blue.svg)](https://github.com/CtrlAltDevelop/indicator_tab_bar/blob/main/LICENSE)
[![live demo](https://img.shields.io/badge/demo-live-brightgreen)](https://ctrlaltdev.me/indicator_tab_bar/)
[![Dart](https://img.shields.io/badge/Dart-%5E3.12-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Flutter](https://img.shields.io/badge/Flutter-%E2%89%A53.44.0-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![last commit](https://img.shields.io/github/last-commit/CtrlAltDevelop/indicator_tab_bar/main)](https://github.com/CtrlAltDevelop/indicator_tab_bar/commits/main)

A tab indicator that draws a **short bar of a fixed width** under the tab
instead of one stretched across it, and a **sliver `AnimatedSwitcher`** for
cross-fading the body each tab selects.

Nothing here imports Material. `TabBar.indicator` takes a plain `Decoration`,
so the indicator works the same whether the `TabBar` comes from
`package:flutter/material.dart` or from the `material_ui` fork — and the sliver
switcher is pure `flutter/widgets`. No assets, no other pub.dev dependency.

![The indicator at five shapes and placements, light and dark](screenshots/indicator.png)

## Install

```bash
flutter pub add indicator_tab_bar
```

Or add it to `pubspec.yaml` yourself — it is a runtime dependency:

```yaml
dependencies:
  indicator_tab_bar: ">=1.6.1 <2.0.0"
```

Requires Flutter 3.44.0 or newer, and so Dart 3.12.0 or newer — that is the
Flutter release which ships it.

## `LineTabIndicator`

`TabBar` sizes its indicator from `TabBarIndicatorSize`, which offers a choice
between the width of the whole tab and the width of its label — both of which
move as the labels do. This one is neither: `indicatorWidth` is the width it
draws, whatever the tab underneath measures, so a row of tabs with labels of
very different lengths still gets underlines of one length.

```dart
TabBar(
  isScrollable: true,
  tabAlignment: TabAlignment.start,
  indicatorSize: TabBarIndicatorSize.label,
  indicator: LineTabIndicator(
    color: theme.colorScheme.primary,
    strokeWidth: 3,
    indicatorWidth: 20,
    radius: 4,
  ),
  tabs: const [
    Tab(text: 'Spot'),
    Tab(text: 'Futures & derivatives'),
    Tab(text: 'Earn'),
  ],
)
```

The bar is a rounded rectangle `strokeWidth` tall and **exactly**
`indicatorWidth` wide, placed inside the tab by `alignment` — bottom centre
unless told otherwise — within the rect `insets` leaves. A tab narrower than the
bar gets one that overhangs it evenly on both sides.

| | |
|---|---|
| `color` | what the bar is filled with |
| `gradient` | fills it in place of `color` — see below — default `null` |
| `strokeWidth` | its height — default `3` |
| `indicatorWidth` | its width, independent of the tab — default `50` |
| `widthFactor` | when set, the bar's width as a fraction of the tab's, in place of `indicatorWidth` — default `null` |
| `radius` | its corner radius, clamped to `strokeWidth / 2` — default `0`, square ends |
| `alignment` | where it sits in the tab — default `Alignment.bottomCenter` |
| `insets` | deflates the rect it is aligned within — default `EdgeInsets.zero` |
| `shadows` | shadows cast by the bar — see below — default none |

`radius` is clamped because past half the height there is nothing left to
round: at or above `strokeWidth / 2` the ends are already semicircles. So
`radius: 4` on a 3-tall bar and `radius: 999` on the same bar draw the same
pill, and the second screenshot row above — `radius: 0` — is the only shape
that reads differently at that thickness.

### Placement

`alignment` and `insets` decide where in the tab the bar lands, and the default
pair — `Alignment.bottomCenter` with no insets — is the underline sitting flush
on the bottom edge.

```dart
LineTabIndicator(
  color: theme.colorScheme.primary,
  indicatorWidth: 20,
  radius: 4,
  // Lift it clear of the bottom edge, so the TabBar divider shows beneath.
  insets: const EdgeInsets.only(bottom: 6),
  // Tuck it under the leading edge of the label instead of centring it;
  // the directional form flips with the reading direction.
  alignment: AlignmentDirectional.bottomStart,
)
```

`Alignment.topCenter` makes it an overline instead, for a `TabBar` that sits
below what it selects, and `Alignment.center` strikes through the label.

### Gradient

`LineTabIndicator.gradient` fills the bar with a `Gradient` rather than a flat
colour. The gradient is laid out across **the bar**, not across the tab, so a
`LinearGradient` runs over exactly `indicatorWidth` logical pixels no matter how
wide the tab is.

```dart
LineTabIndicator.gradient(
  gradient: LinearGradient(
    colors: [theme.colorScheme.primary, theme.colorScheme.tertiary],
  ),
  indicatorWidth: 40,
  strokeWidth: 4,
  radius: 2,
)
```

The shader is rebuilt only when the bar moves, so a gradient indicator sliding
between tabs costs one shader per frame of the slide and none while it rests.

### Shadows

`shadows` takes the same `BoxShadow`s a `BoxDecoration` does, cast by the bar and
following its rounded shape. A zero offset with a blur is a glow:

```dart
LineTabIndicator(
  color: theme.colorScheme.primary,
  indicatorWidth: 24,
  radius: 2,
  shadows: [
    BoxShadow(
      color: theme.colorScheme.primary.withValues(alpha: 0.6),
      blurRadius: 8,
    ),
  ],
)
```

### Elastic stretch

Give the bar `TabController.animation` and an `elasticStretch`, and it widens
about its centre while the selection travels between tabs, snapping back when
it lands. It follows a swipe as well as a tap.

```dart
LineTabIndicator(
  color: theme.colorScheme.primary,
  indicatorWidth: 20,
  radius: 2,
  elasticStretch: 1.5, // 1 doubles the width half way across
  stretchAnimation: controller.animation,
)
```

### Outline and attached corners

`outlineColor` with `outlineWidth` strokes the bar over its fill. `attached: true`
rounds only the corners facing the label, so a bar aligned to the bottom (or
top) edge looks like it grows out of it.

### Shapes, dashes, tab colours and width limits

```dart
LineTabIndicator(
  color: theme.colorScheme.primary,
  shape: LineTabIndicatorShape.triangle, // a pointer towards the label
  indicatorWidth: 14,
  strokeWidth: 7,
)
```

- `dashLength` and `dashGap`, both above `0`, draw the bar in segments.
- `tabColors` gives each tab its own colour, blended as the selection moves. It
  needs `stretchAnimation: controller.animation`.
- `minWidth` and `maxWidth` clamp a `widthFactor` bar.

### Per-tab widths, squash and track height

```dart
LineTabIndicator(
  color: theme.colorScheme.primary,
  stretchAnimation: controller.animation, // needed by the first two
  tabWidths: const [16, 40, 24], // one width per tab, blended on the move
  elasticSquash: 0.5, // thins the bar half way across
  trackColor: theme.dividerColor,
  trackStrokeWidth: 1, // a hairline under a thicker bar
)
```

### Background pill

Besides `backgroundColor`, the pill behind the bar takes a
`backgroundGradient`, `backgroundShadows` and a `backgroundBorder`.

### Value semantics

Two indicators with the same fields are `==`, so `TabBar` does not repaint on a
rebuild that changes nothing, and `Decoration.lerp` interpolates every field —
alignment, insets and gradient included — so it animates across a theme change.
A lerp against `null` fades the fill towards transparent without moving the bar.

## `TabBadge`

A count or dot over a tab's label or icon. A null or zero `count` shows nothing;
above `maxCount` (99) it reads `99+`. The badge hangs over the corner without
resizing the tab, and is announced as "N new".

```dart
Tab(child: TabBadge(count: unread, child: const Text('Inbox')))
Tab(child: TabBadge(dot: true, child: const Text('Alerts')))
```

`label: 'NEW'` shows text instead of a number. `position` picks the corner,
`offset` nudges it (positive `dx` towards the trailing side), and a `duration`
animates the badge appearing, changing and leaving.

`border` rings the badge or dot to set it off from the icon under it, and
`semanticLabel` replaces the screen reader's English "N new" with your own text.

## `TabLabelBuilder`, `TabLabelOpacity` and `TabLabelCrossFade`

```dart
// Fade what a colour cannot tint.
TabLabelOpacity(animation: a, index: 0, child: const Text('🇮🇷'))

// An outlined icon into a filled one.
TabLabelCrossFade(
  animation: a,
  index: 1,
  selectedChild: const Icon(Icons.star),
  child: const Icon(Icons.star_border),
)

// Anything else: proximity is 1 on the tab, 0 a tab away.
TabLabelBuilder(
  animation: a,
  index: 2,
  child: const Icon(Icons.bolt),
  builder: (context, proximity, child) =>
      Transform.translate(offset: Offset(0, -4 * proximity), child: child),
)
```

## `TabLabelWeight`

Animates the label's font weight with the selection, alongside `TabLabelColor`
and `TabLabelScale`:

```dart
Tab(
  child: TabLabelWeight(
    animation: controller.animation!,
    index: i,
    child: Text(label),
  ),
)
```

## `AutoCenterTab`

`TabBar(isScrollable: true)` only scrolls the selected tab into view. Wrap each
tab to have it centred instead:

```dart
TabBar(
  controller: controller,
  isScrollable: true,
  tabs: [
    for (final (i, label) in labels.indexed)
      AutoCenterTab(
        animation: controller.animation!,
        index: i,
        child: Tab(text: label),
      ),
  ],
)
```

`alignment` moves where it settles (`0` leading, `0.5` middle, `1` trailing),
and reduced-motion settings make it jump.

The ends of the bar cannot scroll past their edges, so the first and last tabs
settle as near the middle as the content allows.

## `SliverAnimatedSwitcher`

When the tab body is a **sliver** inside a `CustomScrollView` — a `SliverList`
under a `SliverAppBar`, say — the plain `AnimatedSwitcher` cannot be used, twice
over: it stacks its children in a `Stack`, which is a box, and it wraps them in
box transitions. This keeps the same driving animation but lays the incoming
sliver out on its own and fades it with a `SliverFadeTransition`.

```dart
CustomScrollView(
  slivers: [
    const SliverAppBar(title: Text('History'), pinned: true),
    SliverAnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      switchInCurve: Curves.easeOut,
      child: SliverList.list(
        // The key is what marks this as a *different* sliver.
        key: ValueKey(tab),
        children: rows,
      ),
    ),
  ],
)
```

![The switcher half way through a fade](screenshots/sliver_switcher.png)

As with `AnimatedSwitcher`, the swap is detected by `Widget.canUpdate`: two
slivers of the same runtime type with the same key are the *same* sliver
updated, and nothing animates. Give each branch its own `Key` when they share a
type, as the `SliverList` above does.

`transitionBuilder` replaces the fade with something else — anything that
returns a sliver, so `SliverOpacity` and friends, not `FadeTransition`.

To slide in from the side of the chosen tab while fading:

```dart
transitionBuilder: SliverAnimatedSwitcher.slideFadeTransitionBuilder(
  forward: index > previousIndex,
),
```

`riseFadeTransitionBuilder()` slides the incoming sliver up into place instead.

### Swiping between tabs

`SliverSwipeDetector` reports horizontal flings over a sliver in a vertical
`CustomScrollView`; it follows the reading direction.

```dart
SliverSwipeDetector(
  onNext: () => controller.animateTo(math.min(controller.index + 1, last)),
  onPrevious: () => controller.animateTo(math.max(controller.index - 1, 0)),
  sliver: SliverAnimatedSwitcher(child: body),
)
```

Trackpad swipes count too. Set `minDistance` to also accept a long, slow drag.

## `SliverTabStack`

Like `IndexedStack`, for slivers: each tab is built when first shown and keeps
its state afterwards; hidden tabs are not laid out. Use it in place of
`SliverAnimatedSwitcher` when a tab must not reset on return. Rows of a lazy
list that scroll out of range are still dropped, as in any list, so keep those
that hold state alive with `AutomaticKeepAliveClientMixin`.

```dart
SliverTabStack(
  index: controller.index,
  itemCount: 3,
  itemBuilder: (context, index) => RowsSliver(index),
)
```

## `TabScrollMemory`

Tabs that share one `CustomScrollView` share its scroll offset. This remembers
one per tab; `headerExtent` is the part, such as a collapsing app bar, that all
tabs share.

```dart
final memory = TabScrollMemory(scrollController, headerExtent: 200);
// When the tab changes, beside the setState that swaps the body:
memory.switchTo(controller.index);
```

### Only the incoming sliver animates

Slivers cannot be overlaid — there is no sliver `Stack` to hold the old one
over the new — so the outgoing sliver is removed the moment the swap begins,
and what you see is the incoming one fading up in the space it leaves. That is
why there is no `switchOutCurve` or `reverseDuration` here: there would be no
outgoing animation for them to shape.

## Example

`example/` is a runnable app: a scrollable `TabBar` with the indicator under
it, live controls for every field — the three metrics, the inset, the placement
and the gradient — and a `CustomScrollView` whose body sliver is swapped per
tab.

**[Try it in the browser →](https://ctrlaltdev.me/indicator_tab_bar/)**
The live demo is the same app, built for the web and redeployed whenever `main`
changes.

```bash
cd example && flutter run
```

The images above are rendered from the real widgets, so they can be
regenerated whenever the package changes:

```bash
cd example && flutter test --update-goldens test/screenshots_test.dart
```

## Development

```bash
flutter pub get
flutter analyze
flutter test
```

Issues: <https://github.com/CtrlAltDevelop/indicator_tab_bar/issues>

## Licence

BSD-3-Clause — see [LICENSE](LICENSE).
