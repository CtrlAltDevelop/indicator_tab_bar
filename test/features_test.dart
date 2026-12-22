import 'package:flutter_test/flutter_test.dart';
import 'package:indicator_tab_bar/indicator_tab_bar.dart';
import 'package:material_ui/material_ui.dart';

class _Canvas extends TestRecordingCanvas {
  final List<RRect> rrects = <RRect>[];
  final List<Path> paths = <Path>[];
  final List<Color> colors = <Color>[];

  @override
  void drawRRect(RRect rrect, Paint paint) {
    rrects.add(rrect);
    colors.add(paint.color);
  }

  @override
  void drawPath(Path path, Paint paint) => paths.add(path);
}

const Color _black = Color(0xFF000000);
const Size _tab = Size(100, 40);

_Canvas _paint(LineTabIndicator indicator) {
  final canvas = _Canvas();
  indicator.createBoxPainter().paint(
    canvas,
    Offset.zero,
    const ImageConfiguration(size: _tab),
  );
  return canvas;
}

void main() {
  test('a triangle points at the label and is hit only inside', () {
    const up = LineTabIndicator(
      color: _black,
      shape: LineTabIndicatorShape.triangle,
      indicatorWidth: 20,
      strokeWidth: 10,
      shadows: <BoxShadow>[BoxShadow()],
    );
    final canvas = _paint(up);
    expect(canvas.rrects, isEmpty);
    expect(canvas.paths, hasLength(2)); // shadow and fill
    expect(canvas.paths.last.getBounds(), const Rect.fromLTRB(40, 30, 60, 40));
    expect(up.hitTest(_tab, const Offset(50, 32)), isTrue);
    expect(up.hitTest(_tab, const Offset(42, 32)), isFalse);

    final down = up.copyWith(alignment: Alignment.topCenter);
    expect(down.hitTest(_tab, const Offset(42, 1)), isTrue);
    expect(down.hitTest(_tab, const Offset(42, 8)), isFalse);
  });

  test('a dashed bar is cut into segments ending at the bar', () {
    final bars = _paint(
      const LineTabIndicator(
        color: _black,
        indicatorWidth: 25,
        dashLength: 10,
        dashGap: 5,
      ),
    ).rrects;
    expect(bars.map((r) => r.width), <double>[10, 10]);
    expect(bars.first.left, 37.5);
    expect(bars.last.right, 62.5);
  });

  test('tab colours blend with the selection position', () {
    LineTabIndicator at(double value) => LineTabIndicator(
      color: _black,
      tabColors: const <Color>[Color(0xFFFF0000), Color(0xFF0000FF)],
      stretchAnimation: AlwaysStoppedAnimation<double>(value),
    );
    expect(_paint(at(0)).colors.single, const Color(0xFFFF0000));
    expect(_paint(at(0.5)).colors.single.r, closeTo(0.5, 0.01));
    expect(_paint(at(7)).colors.single, const Color(0xFF0000FF));
    expect(
      LineTabIndicator.lerp(at(0), null, 1)!.tabColors!.every((c) => c.a == 0),
      isTrue,
    );
  });

  test('minWidth and maxWidth clamp a widthFactor bar only', () {
    const half = LineTabIndicator(color: _black, widthFactor: 0.5);
    expect(_paint(half.copyWith(maxWidth: 30)).rrects.single.width, 30);
    expect(_paint(half.copyWith(minWidth: 70)).rrects.single.width, 70);
    expect(
      _paint(
        const LineTabIndicator(color: _black, maxWidth: 30),
      ).rrects.single.width,
      50,
    );
  });

  test('new indicator fields are part of identity', () {
    const base = LineTabIndicator(color: _black);
    for (final other in <LineTabIndicator>[
      base.copyWith(shape: LineTabIndicatorShape.triangle),
      base.copyWith(dashLength: 1),
      base.copyWith(dashGap: 1),
      base.copyWith(tabColors: const <Color>[_black]),
      base.copyWith(minWidth: 1),
      base.copyWith(maxWidth: 1),
    ]) {
      expect(other, isNot(base));
      expect(other, other.copyWith());
      expect(other.hashCode, other.copyWith().hashCode);
      expect(LineTabIndicator.lerp(base, other, 1), other);
    }
  });

  testWidgets('TabLabelWeight follows the selection', (tester) async {
    final animation = AnimationController(vsync: tester, upperBound: 5);
    addTearDown(animation.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: TabLabelWeight(
          animation: animation,
          index: 1,
          child: const Text('w'),
        ),
      ),
    );
    FontWeight? weight() =>
        DefaultTextStyle.of(tester.element(find.text('w'))).style.fontWeight;
    expect(weight(), FontWeight.w400);
    animation.value = 1;
    await tester.pump();
    expect(weight(), FontWeight.w700);
  });

  Widget badge(TabBadge child) => MaterialApp(home: Center(child: child));
  const host = SizedBox(width: 60, height: 20);

  testWidgets('a badge shows a text label over the count', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      badge(const TabBadge(label: 'NEW', count: 3, child: host)),
    );
    expect(find.text('NEW'), findsOneWidget);
    expect(find.text('3'), findsNothing);
    expect(find.bySemanticsLabel('NEW'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a badge moves with position and offset', (tester) async {
    await tester.pumpWidget(
      badge(
        const TabBadge(
          dot: true,
          position: TabBadgePosition.bottomStart,
          offset: Offset(2, 3),
          child: host,
        ),
      ),
    );
    final box = tester.getRect(find.byType(SizedBox).first);
    final dot = tester.getRect(find.byKey(TabBadge.dotKey));
    expect(dot.left, box.left - 6 + 2);
    expect(dot.bottom, box.bottom + 4 + 3);
  });

  testWidgets('an animated badge appears, changes and leaves', (tester) async {
    const d = Duration(milliseconds: 200);
    Widget at(int count) =>
        badge(TabBadge(count: count, duration: d, child: host));
    await tester.pumpWidget(at(0));
    await tester.pumpWidget(at(1));
    await tester.pumpAndSettle();
    await tester.pumpWidget(at(2));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    await tester.pumpAndSettle();
    await tester.pumpWidget(at(0));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('2'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('2'), findsNothing);
  });

  for (final (direction, forward, sign) in <(TextDirection, bool, double)>[
    (TextDirection.ltr, true, 1),
    (TextDirection.ltr, false, -1),
    (TextDirection.rtl, true, -1),
  ]) {
    testWidgets('slide-fade enters from the side: $direction $forward', (
      tester,
    ) async {
      var taps = 0;
      Widget app(String label) => Directionality(
        textDirection: direction,
        child: CustomScrollView(
          slivers: <Widget>[
            SliverAnimatedSwitcher(
              transitionBuilder:
                  SliverAnimatedSwitcher.slideFadeTransitionBuilder(
                    forward: forward,
                  ),
              child: SliverToBoxAdapter(
                key: ValueKey<String>(label),
                child: GestureDetector(
                  onTap: () => taps++,
                  child: SizedBox(
                    height: 100,
                    child: Center(child: Text(label)),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
      await tester.pumpWidget(app('a'));
      final rest = tester.getCenter(find.text('a')).dx;
      await tester.pumpWidget(app('b'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final mid = tester.getCenter(find.text('b')).dx;
      expect((mid - rest) * sign, closeTo(100, 1)); // 800 * 0.25 * 0.5
      await tester.tap(find.text('b'));
      expect(taps, 1);
      await tester.pumpAndSettle();
      expect(tester.getCenter(find.text('b')).dx, rest);
    });
  }

  for (final (direction, left) in <(TextDirection, String)>[
    (TextDirection.ltr, 'next'),
    (TextDirection.rtl, 'previous'),
  ]) {
    testWidgets('a sliver swipe reports $left for a left fling: $direction', (
      tester,
    ) async {
      final calls = <String>[];
      await tester.pumpWidget(
        Directionality(
          textDirection: direction,
          child: CustomScrollView(
            slivers: <Widget>[
              SliverSwipeDetector(
                onNext: () => calls.add('next'),
                onPrevious: () => calls.add('previous'),
                sliver: const SliverToBoxAdapter(
                  child: SizedBox(height: 100, child: Text('body')),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.fling(find.text('body'), const Offset(-200, 0), 1000);
      expect(calls, <String>[left]);
      // Too slow, and outside the sliver.
      await tester.timedDrag(
        find.text('body'),
        const Offset(-100, 0),
        const Duration(seconds: 2),
      );
      await tester.flingFrom(
        const Offset(400, 500),
        const Offset(-200, 0),
        1000,
      );
      expect(calls, hasLength(1));
    });
  }
}
