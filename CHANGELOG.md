# Changelog

## 1.7.0 - 2026-12-30

- `LineTabIndicator.tabWidths`, `elasticSquash` and `trackStrokeWidth`.
- `LineTabIndicator.backgroundGradient`, `backgroundShadows` and
  `backgroundBorder`.
- `TabBadge.border` and `semanticLabel`.
- `TabLabelBuilder`, `TabLabelOpacity` and `TabLabelCrossFade`.
- `AutoCenterTab.alignment`.
- `SliverAnimatedSwitcher.riseFadeTransitionBuilder`.
- `SliverSwipeDetector.minDistance`.
- `SliverTabStack` — a sliver `IndexedStack` that keeps each tab's state.
- `TabScrollMemory` — a scroll offset per tab in a shared scroll view.
- Fixed: a `TabBadge` appearing or disappearing rebuilt its child from scratch,
  losing its state, and a badge loosened the child's constraints.
- Fixed: `AutoCenterTab` animated under reduced-motion settings.
- Fixed: `SliverSwipeDetector` ignored trackpad swipes, and with no callbacks
  still took drags from a `PageView` around it.
- Fixed: `trackColor` and `backgroundInsets` were missing from
  `LineTabIndicator`'s diagnostics, and insets wider than the tab gave the
  track a negative width.

## 1.6.1

No change to the package's API or behaviour.

- Search engines: canonical URL, clearer title, description and introduction on the published web page.
- CI: updated the GitHub Actions versions used by the workflows.

## 1.6.0

- `LineTabIndicator.shape` — a `triangle` pointer as well as the bar.
- `LineTabIndicator.dashLength` and `dashGap` — a segmented bar.
- `LineTabIndicator.tabColors` — one colour per tab, blended on the move.
- `LineTabIndicator.minWidth` and `maxWidth` — limits for a `widthFactor` bar.
- `TabLabelWeight` — animates the label's font weight with the selection.
- `TabBadge.label`, `position`, `offset` and `duration` — text badges, placement
  and animated appear, disappear and change.
- `SliverAnimatedSwitcher.slideFadeTransitionBuilder` — a directional
  slide-and-fade.
- `SliverSwipeDetector` — swipe the body to change tabs.
- Fixed: `AutoCenterTab` ignored the first jump selection, never centred the
  initially selected tab, and kept a stale selection when `index` or `animation`
  changed.
- Behaviour change: `AutoCenterTab` scrolls only the tab bar, no longer the
  page around it.
- Behaviour change: a lerp between a gradient bar and a flat one, in either
  direction, now blends from the flat colour instead of fading and popping.
- Performance: the painter caches the track's geometry, and `TabLabelColor` and
  `TabLabelScale` rebuild only when their tab's selection amount changes.

## 1.5.0

- `LineTabIndicator.elasticStretch` and `stretchAnimation` — the bar stretches
  about its centre while the selection moves between tabs (pass
  `controller.animation`), and snaps back on arrival; follows swipes.
- `LineTabIndicator.outlineColor` and `outlineWidth` — a stroke around the bar.
- `LineTabIndicator.attached` — rounds only the corners facing the label, so
  the bar grows out of the tab's edge (top or bottom alignment).
- `LineTabIndicator.backgroundColor`, `backgroundRadius` and `backgroundInsets` —
  a pill behind the selected tab, under the bar.
- `LineTabIndicator.trackColor` — a full-width track drawn beneath the bar.
- `TabLabelColor` — smoothly blends a tab's label and icon colour between
  selected and unselected as the selection moves.
- `TabLabelScale` — enlarges the selected tab's label, animated with the selection.
- `TabBadge` — a count (capped at `99+`) or dot badge over a tab's label or icon.
- `AutoCenterTab` — scrolls a scrollable `TabBar` so the selected tab is centred.
- Performance: the painter resolves the bar's alignment, insets and corner
  clamping once per size and direction, not on every paint.
- All additions are optional; the existing API is unchanged.

## 1.4.1

- Licensed under BSD-3-Clause. Requires a newer Dart SDK and Flutter; dependencies upgraded. No change to the public API.

## 1.4.0

- `LineTabIndicator.widthFactor` — sizes the bar as a fraction of the tab's
  width instead of the fixed `indicatorWidth`, so the bar scales with the tab.
  It lerps while both sides have one, and switches at the midpoint otherwise.
- Performance: the painter builds each shadow's `Paint` (and its blur
  `MaskFilter`) once rather than on every frame.
- The example is published as a live demo on GitHub Pages.

## 1.3.0

- `LineTabIndicator.shadows` — shadows cast by the bar, painted beneath it. A
  zero-offset shadow with a blur is a glow. They follow the bar's shape, lerp
  with it, and fade with it when one side of a lerp is `null`.
- Fixed: the gradient shader a `LineTabIndicator` built was never disposed, so
  a bar sliding between tabs left one native shader per frame to the garbage
  collector. The painter now disposes the shader it replaces and the one it
  holds when `TabBar` disposes the painter.
- `SliverAnimatedSwitcher` swaps at once when the platform asks for reduced
  motion (`MediaQuery.disableAnimations`).
- Releases are published to pub.dev from a version tag by
  `.github/workflows/publish.yml`.

## 1.2.1

- No change to the published code. CI now runs on `macos-latest`, the platform
  the example's screenshot goldens are recorded on, so they no longer fail over
  pixels nobody changed.

## 1.2.0

- Fixed: `LineTabIndicator.lerp` no longer trips the non-negative asserts on
  `strokeWidth`, `indicatorWidth` or `radius` when an overshooting curve
  (`elasticOut`, `easeOutBack`) drives `t` outside 0..1; they are floored at 0.
- Fixed: a gradient bar repainted with the same rect but a different text
  direction no longer reuses a shader built for the old direction, so
  directional gradients (`AlignmentDirectional`, `GradientRotation`) follow the
  reading direction.
- CI moved to the shared reusable workflow in CtrlAltDevelop/ci-workflows:
  formatting, `analyze --fatal-infos`, the tests, the example, a changelog
  entry per version, and a pana score with no points lost.
- Dependency bounds are explicit ranges rather than carets — a floor that
  resolves on the supported SDK, the next major as the ceiling — so a consumer
  already on an older version in the same major is not forced to move.
- The README carries the pub, pub points, CI and licence badges the other
  packages here carry.

## 1.1.0

- `LineTabIndicator.alignment` — where the bar sits inside the tab. It still
  defaults to `Alignment.bottomCenter`, so nothing moves unless you ask;
  `Alignment.topCenter` makes it an overline for a `TabBar` below what it
  selects, and `AlignmentDirectional.bottomStart` tucks it under the leading
  edge of the label and flips with the reading direction.
- `LineTabIndicator.insets` — deflates the rect the bar is aligned within, so
  an underline can be lifted clear of the bottom edge and let the `TabBar`
  divider show beneath it.
- `LineTabIndicator.gradient` constructor — fills the bar with a `Gradient`
  instead of a flat colour. The gradient is laid out across the bar itself, not
  across the tab, so it runs over exactly `indicatorWidth` logical pixels, and
  its shader is rebuilt only when the bar moves.
- `hitTest`, `getClipPath` and painting now resolve `TextDirection`, falling
  back to `TextDirection.ltr` for callers that have none to give.
- A null side of `lerp` now fades the fill towards transparent without moving
  the bar, gradients included, instead of lerping the colour alone.
- `copyWith`, `==`, `hashCode` and `debugFillProperties` cover the new fields.

## 1.0.0

- First release.
- `LineTabIndicator` — a `TabBar.indicator` decoration that draws a bar of a
  fixed `indicatorWidth`, centred on the bottom edge of the tab, rather than
  one sized to the tab or to its label. A tab narrower than the bar gets one
  that overhangs it evenly.
- The bar is a rounded rectangle `strokeWidth` tall and exactly
  `indicatorWidth` wide, with `radius` clamped to `strokeWidth / 2` — past half
  the height the ends are already semicircles and there is nothing left to
  round.
- Value semantics: `==`, `hashCode`, `copyWith`, `debugFillProperties`, and
  `lerpFrom`/`lerpTo` over every field, so the indicator animates across a
  theme change and a rebuild that changes nothing does not repaint.
- `hitTest` and `getClipPath` describe the bar itself, not the whole rect it
  was laid out in.
- `SliverAnimatedSwitcher` — an `AnimatedSwitcher` for slivers, for a tab body
  living in a `CustomScrollView`. The plain one stacks its children in a `Stack`
  and wraps them in box transitions, neither of which a sliver survives.
- Only the incoming sliver animates: slivers cannot be overlaid, so the
  outgoing one is dropped as the swap begins. `switchOutCurve` and
  `reverseDuration` are deliberately absent rather than present and inert.
- `transitionBuilder` for a transition other than the default
  `SliverFadeTransition`.
- No Material import anywhere in `lib/`. `TabBar.indicator` takes a plain
  `Decoration`, so the indicator serves a `TabBar` from
  `package:flutter/material.dart` and one from the `material_ui` fork alike.
- README images are generated from the real widgets by
  `example/test/screenshots_test.dart`.
