import 'package:flutter_test/flutter_test.dart';
import 'package:indicator_tab_bar/indicator_tab_bar.dart';
import 'package:material_ui/material_ui.dart';

class _Canvas extends TestRecordingCanvas {
  final List<RRect> rrects = <RRect>[];
  final List<Paint> paints = <Paint>[];

  @override
  void drawRRect(RRect rrect, Paint paint) {
    rrects.add(rrect);
    paints.add(paint);
    super.drawRRect(rrect, paint);
  }
}

_Canvas _paintOnce(
  LineTabIndicator indicator, {
  Offset offset = Offset.zero,
  BoxPainter? painter,
}) {
  final _Canvas canvas = _Canvas();
  (painter ?? indicator.createBoxPainter()).paint(
    canvas,
    offset,
    const ImageConfiguration(size: Size(100, 40)),
  );
  return canvas;
}

void main() {
  group('elastic stretch', () {
    LineTabIndicator at(double value, {double stretch = 1}) => LineTabIndicator(
      color: const Color(0xFF000000),
      indicatorWidth: 20,
      elasticStretch: stretch,
      stretchAnimation: AlwaysStoppedAnimation<double>(value),
    );

    test('rests at indicatorWidth on a whole tab index', () {
      expect(_paintOnce(at(1.0)).rrects.single.width, 20);
    });

    test('stretches to its widest half way between tabs, about its centre', () {
      final RRect bar = _paintOnce(at(0.5)).rrects.single;
      expect(bar.width, closeTo(40, 1e-9));
      expect(bar.center.dx, closeTo(50, 1e-9));
    });

    test('does nothing without an animation or with zero stretch', () {
      expect(
        _paintOnce(
          const LineTabIndicator(
            color: Color(0xFF000000),
            indicatorWidth: 20,
            elasticStretch: 1,
          ),
        ).rrects.single.width,
        20,
      );
      expect(_paintOnce(at(0.5, stretch: 0)).rrects.single.width, 20);
    });

    test('takes part in equality, copyWith and lerp', () {
      final LineTabIndicator a = at(0.5);
      expect(a, a.copyWith());
      expect(a == a.copyWith(elasticStretch: 2), isFalse);
      expect(
        LineTabIndicator.lerp(
          a,
          a.copyWith(elasticStretch: 3),
          0.5,
        )!.elasticStretch,
        2,
      );
    });
  });

  group('outline', () {
    test('strokes the bar on top of the fill', () {
      final _Canvas canvas = _paintOnce(
        const LineTabIndicator(
          color: Color(0xFF000000),
          outlineColor: Color(0xFFFF0000),
          outlineWidth: 2,
        ),
      );
      expect(canvas.paints, hasLength(2));
      expect(canvas.paints.last.style, PaintingStyle.stroke);
      expect(canvas.paints.last.color, const Color(0xFFFF0000));
      expect(canvas.paints.last.strokeWidth, 2);
    });

    test('is skipped with no colour or a zero width', () {
      expect(
        _paintOnce(
          const LineTabIndicator(color: Color(0xFF000000), outlineWidth: 2),
        ).paints,
        hasLength(1),
      );
      expect(
        _paintOnce(
          const LineTabIndicator(
            color: Color(0xFF000000),
            outlineColor: Color(0xFFFF0000),
          ),
        ).paints,
        hasLength(1),
      );
    });

    test('takes part in equality and lerp', () {
      const LineTabIndicator a = LineTabIndicator(
        color: Color(0xFF000000),
        outlineColor: Color(0xFFFF0000),
        outlineWidth: 2,
      );
      expect(a == a.copyWith(outlineWidth: 3), isFalse);
      expect(
        LineTabIndicator.lerp(
          a,
          a.copyWith(outlineWidth: 4),
          0.5,
        )!.outlineWidth,
        3,
      );
    });
  });

  group('attached', () {
    test('a bottom bar rounds only its top corners', () {
      final RRect bar = _paintOnce(
        const LineTabIndicator(
          color: Color(0xFF000000),
          strokeWidth: 6,
          radius: 3,
          attached: true,
        ),
      ).rrects.single;
      expect(bar.tlRadius, const Radius.circular(3));
      expect(bar.trRadius, const Radius.circular(3));
      expect(bar.blRadius, Radius.zero);
      expect(bar.brRadius, Radius.zero);
    });

    test('a top bar rounds only its bottom corners', () {
      final RRect bar = _paintOnce(
        const LineTabIndicator(
          color: Color(0xFF000000),
          strokeWidth: 6,
          radius: 3,
          alignment: Alignment.topCenter,
          attached: true,
        ),
      ).rrects.single;
      expect(bar.tlRadius, Radius.zero);
      expect(bar.blRadius, const Radius.circular(3));
    });

    test('is off by default', () {
      final RRect bar = _paintOnce(
        const LineTabIndicator(
          color: Color(0xFF000000),
          strokeWidth: 6,
          radius: 3,
        ),
      ).rrects.single;
      expect(bar.blRadius, const Radius.circular(3));
    });
  });

  group('painter cache', () {
    test('a reused painter follows the offset and a size change', () {
      const LineTabIndicator indicator = LineTabIndicator(
        color: Color(0xFF000000),
        indicatorWidth: 20,
      );
      final BoxPainter painter = indicator.createBoxPainter();
      expect(
        _paintOnce(
          indicator,
          offset: const Offset(10, 0),
          painter: painter,
        ).rrects.single.left,
        50,
      );
      expect(
        _paintOnce(
          indicator,
          offset: const Offset(200, 0),
          painter: painter,
        ).rrects.single.left,
        240,
      );
      final _Canvas wide = _Canvas();
      painter.paint(
        wide,
        Offset.zero,
        const ImageConfiguration(size: Size(200, 40)),
      );
      expect(wide.rrects.single.left, 90);
    });
  });

  group('TabBadge', () {
    testWidgets('shows the count, caps it and hides at zero', (tester) async {
      Future<void> pump(int? count, {bool dot = false}) => tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: TabBadge(count: count, dot: dot, child: const Text('Inbox')),
        ),
      );

      await pump(3);
      expect(find.text('3'), findsOneWidget);
      await pump(120);
      expect(find.text('99+'), findsOneWidget);
      await pump(0);
      expect(find.text('0'), findsNothing);
      await pump(null);
      expect(find.text('Inbox'), findsOneWidget);
    });

    testWidgets('a dot shows with no number', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: TabBadge(dot: true, child: Text('Inbox')),
        ),
      );
      expect(find.byKey(TabBadge.dotKey), findsOneWidget);
    });

    testWidgets('announces the count to screen readers', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: TabBadge(count: 5, child: Text('Inbox')),
        ),
      );
      expect(find.bySemanticsLabel('5 new'), findsOneWidget);
      handle.dispose();
    });
  });

  group('AutoCenterTab', () {
    testWidgets('scrolls the selected tab to the middle of the bar', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(300, 100));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final TabController controller = TabController(
        length: 10,
        vsync: const TestVSync(),
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(
              bottom: TabBar(
                controller: controller,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: <Widget>[
                  for (int i = 0; i < 10; i++)
                    AutoCenterTab(
                      animation: controller.animation!,
                      index: i,
                      child: Tab(text: 'Tab number $i'),
                    ),
                ],
              ),
            ),
          ),
        ),
      );

      controller.index = 7;
      await tester.pumpAndSettle();

      final Rect tab = tester.getRect(find.text('Tab number 7'));
      expect(tab.center.dx, closeTo(150, 2));
    });
  });
}
