import 'package:flutter_test/flutter_test.dart';
import 'package:indicator_tab_bar/indicator_tab_bar.dart';
import 'package:material_ui/material_ui.dart';

const int _count = 10;

Widget _bar(
  Animation<double> animation,
  ScrollController scroll, {
  int Function(int)? indexOf,
}) => MaterialApp(
  home: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: 300,
      height: 50,
      child: SingleChildScrollView(
        controller: scroll,
        scrollDirection: Axis.horizontal,
        child: Row(
          children: <Widget>[
            for (int i = 0; i < _count; i++)
              AutoCenterTab(
                animation: animation,
                index: indexOf?.call(i) ?? i,
                child: const SizedBox(width: 100, height: 50),
              ),
          ],
        ),
      ),
    ),
  ),
);

/// The offset that puts 100-wide tab [i] in the middle of a 300-wide view.
double _centred(int i) => i * 100.0 - 100;

void main() {
  testWidgets('the first jump selection is centred', (tester) async {
    final animation = AnimationController(
      vsync: tester,
      upperBound: _count.toDouble(),
    );
    addTearDown(animation.dispose);
    final scroll = ScrollController();
    await tester.pumpWidget(_bar(animation, scroll));
    animation.value = 5;
    await tester.pumpAndSettle();
    expect(scroll.offset, _centred(5));
  });

  testWidgets('the initially selected tab is centred', (tester) async {
    final scroll = ScrollController();
    await tester.pumpWidget(_bar(const AlwaysStoppedAnimation(5), scroll));
    await tester.pumpAndSettle();
    expect(scroll.offset, _centred(5));
  });

  testWidgets('a new animation or index re-reads the selection', (
    tester,
  ) async {
    final scroll = ScrollController();
    await tester.pumpWidget(_bar(const AlwaysStoppedAnimation(0), scroll));
    await tester.pumpWidget(_bar(const AlwaysStoppedAnimation(5), scroll));
    await tester.pumpAndSettle();
    expect(scroll.offset, _centred(5));

    await tester.pumpWidget(
      _bar(
        const AlwaysStoppedAnimation(5),
        scroll,
        indexOf: (i) => i == 7 ? 5 : (i == 5 ? 7 : i),
      ),
    );
    await tester.pumpAndSettle();
    expect(scroll.offset, _centred(7));
  });

  testWidgets('centring leaves the outer page where it is', (tester) async {
    final outer = ScrollController();
    final animation = AnimationController(vsync: tester, upperBound: 10);
    addTearDown(animation.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: ListView(
          controller: outer,
          children: <Widget>[
            const SizedBox(height: 100),
            SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: <Widget>[
                  for (int i = 0; i < _count; i++)
                    AutoCenterTab(
                      animation: animation,
                      index: i,
                      child: const SizedBox(width: 200),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 2000),
          ],
        ),
      ),
    );
    animation.value = 2;
    await tester.pumpAndSettle();
    expect(outer.offset, 0);
  });

  test('a gradient to flat lerp blends without fading out', () {
    const gradient = LineTabIndicator.gradient(
      gradient: LinearGradient(
        colors: <Color>[Color(0xFFFF0000), Color(0xFFFF0000)],
      ),
    );
    const flat = LineTabIndicator(color: Color(0xFF0000FF));
    for (final (a, b) in [(gradient, flat), (flat, gradient)]) {
      final mid = LineTabIndicator.lerp(a, b, 0.5)!.gradient!;
      for (final color in mid.colors) {
        expect(color.a, 1.0);
        expect(color.r, closeTo(0.5, 0.01));
        expect(color.b, closeTo(0.5, 0.01));
      }
    }
    expect(LineTabIndicator.lerp(gradient, flat, 1)!.gradient, isNull);
    expect(LineTabIndicator.lerp(flat, gradient, 0)!.gradient, isNull);
  });
}
