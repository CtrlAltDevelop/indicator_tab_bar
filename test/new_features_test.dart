import 'package:flutter/gestures.dart';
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
  }
}

const Color _black = Color(0xFF000000);
const Color _red = Color(0xFFFF0000);

_Canvas _paint(LineTabIndicator indicator) {
  final _Canvas canvas = _Canvas();
  indicator.createBoxPainter().paint(
    canvas,
    Offset.zero,
    const ImageConfiguration(size: Size(100, 40)),
  );
  return canvas;
}

Widget _app(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

Widget _scroll(List<Widget> slivers, {ScrollController? controller}) =>
    MaterialApp(
      home: CustomScrollView(controller: controller, slivers: slivers),
    );

Widget _rows(String name, {int count = 100}) => SliverList.builder(
  key: ValueKey<String>(name),
  itemCount: count,
  itemBuilder: (_, int i) => SizedBox(height: 50, child: Text('$name $i')),
);

void main() {
  group('LineTabIndicator', () {
    const AlwaysStoppedAnimation<double> half = AlwaysStoppedAnimation<double>(
      0.5,
    );

    test('tabWidths blends the widths around the selection', () {
      const LineTabIndicator indicator = LineTabIndicator(
        color: _black,
        tabWidths: <double>[10, 30],
        stretchAnimation: half,
      );
      expect(_paint(indicator).rrects.single.width, 20);
      expect(
        indicator.hitTest(const Size(100, 40), const Offset(45, 39)),
        true,
      );
      expect(
        indicator.hitTest(const Size(100, 40), const Offset(30, 39)),
        false,
      );
    });

    test('tabWidths follows the animation with one painter', () {
      final AnimationController c = AnimationController(
        vsync: const TestVSync(),
        upperBound: 2,
      );
      addTearDown(c.dispose);
      final BoxPainter painter = LineTabIndicator(
        color: _black,
        tabWidths: const <double>[10, 30],
        stretchAnimation: c,
      ).createBoxPainter();
      double width() {
        final _Canvas canvas = _Canvas();
        painter.paint(
          canvas,
          Offset.zero,
          const ImageConfiguration(size: Size(100, 40)),
        );
        return canvas.rrects.single.width;
      }

      expect(width(), 10);
      c.value = 2;
      expect(width(), 30);
    });

    test('elasticSquash thins the bar, keeping the aligned edge', () {
      final RRect bottom = _paint(
        const LineTabIndicator(
          color: _black,
          strokeWidth: 4,
          elasticSquash: 0.5,
          stretchAnimation: half,
        ),
      ).rrects.single;
      expect((bottom.top, bottom.bottom), (38, 40));
      final RRect top = _paint(
        const LineTabIndicator(
          color: _black,
          strokeWidth: 4,
          elasticSquash: 0.5,
          stretchAnimation: half,
          alignment: Alignment.topCenter,
        ),
      ).rrects.single;
      expect((top.top, top.bottom), (0, 2));
    });

    test('trackStrokeWidth sets the track height alone', () {
      final List<RRect> drawn = _paint(
        const LineTabIndicator(
          color: _black,
          strokeWidth: 4,
          trackColor: _red,
          trackStrokeWidth: 1,
        ),
      ).rrects;
      expect(drawn.first.height, 1);
      expect(drawn.first.bottom, 40);
      expect(drawn.last.height, 4);
    });

    test('background shadows, gradient and border paint under the bar', () {
      final _Canvas canvas = _paint(
        const LineTabIndicator(
          color: _black,
          backgroundGradient: LinearGradient(colors: <Color>[_red, _black]),
          backgroundShadows: <BoxShadow>[BoxShadow(blurRadius: 2)],
          backgroundBorder: BorderSide(color: _red, width: 2),
        ),
      );
      expect(canvas.rrects, hasLength(4));
      expect(canvas.paints[1].shader, isNotNull);
      expect(canvas.paints[2].style, PaintingStyle.stroke);
      expect(canvas.rrects[2].width, 98);
    });

    test('new fields take part in equality, copyWith, lerp and fading', () {
      const LineTabIndicator a = LineTabIndicator(color: _black);
      final LineTabIndicator b = a.copyWith(
        tabWidths: <double>[1],
        elasticSquash: 1,
        trackStrokeWidth: 1,
        backgroundGradient: const LinearGradient(colors: <Color>[_red, _red]),
        backgroundShadows: const <BoxShadow>[BoxShadow(color: _red)],
        backgroundBorder: const BorderSide(color: _red, width: 2),
      );
      expect(a == b, isFalse);
      expect(b, b.copyWith());
      expect(b.hashCode, b.copyWith().hashCode);
      final LineTabIndicator mid = LineTabIndicator.lerp(a, b, 0.5)!;
      expect(mid.elasticSquash, 0.5);
      expect(mid.trackStrokeWidth, 2);
      expect(mid.backgroundGradient, isNotNull);
      expect(mid.backgroundShadows, hasLength(1));
      expect(mid.backgroundBorder.width, 1);
      expect(LineTabIndicator.lerp(a, b, 2)!.elasticSquash, 1);
      expect(
        LineTabIndicator.lerp(null, b, 0)!.backgroundShadows.single.color.a,
        0,
      );
    });

    test('diagnostics name the track colour and background insets', () {
      final String text = const LineTabIndicator(
        color: _black,
        trackColor: _red,
        backgroundInsets: EdgeInsets.all(2),
      ).toString();
      expect(text, contains('trackColor'));
      expect(text, contains('backgroundInsets'));
    });

    test('no drawn width goes negative', () {
      final List<RRect> wide = _paint(
        const LineTabIndicator(
          color: _black,
          trackColor: _red,
          insets: EdgeInsets.symmetric(horizontal: 80),
        ),
      ).rrects;
      expect(wide.first.width, 0);
      final List<RRect> negative = _paint(
        const LineTabIndicator(
          color: _black,
          tabWidths: <double>[-10],
          stretchAnimation: AlwaysStoppedAnimation<double>(0),
        ),
      ).rrects;
      expect(negative.single.width, 0);
    });
  });

  group('TabBadge', () {
    testWidgets('a badge appearing keeps the child state', (tester) async {
      Widget badge(int count) =>
          _app(TabBadge(count: count, child: const TextField()));
      await tester.pumpWidget(badge(0));
      await tester.enterText(find.byType(TextField), 'kept');
      await tester.pumpWidget(badge(1));
      expect(find.text('kept'), findsOneWidget);
      await tester.pumpWidget(badge(0));
      expect(find.text('kept'), findsOneWidget);
    });

    testWidgets('a badge leaves tight constraints on the child', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const SizedBox(
            width: 200,
            height: 100,
            child: TabBadge(count: 1, child: ColoredBox(color: _red)),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(ColoredBox).last),
        const Size(200, 100),
      );
    });

    testWidgets('semanticLabel and border apply', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          const TabBadge(
            count: 3,
            semanticLabel: '3 unread',
            border: BorderSide(width: 2),
            child: SizedBox.square(dimension: 20),
          ),
        ),
      );
      expect(find.bySemanticsLabel('3 unread'), findsOneWidget);
      final DecoratedBox box = tester.widget(find.byType(DecoratedBox).last);
      expect((box.decoration as BoxDecoration).border, isNotNull);
      handle.dispose();
    });
  });

  group('tab labels', () {
    testWidgets('builder gets the proximity and the child', (tester) async {
      final AnimationController c = AnimationController(
        vsync: const TestVSync(),
      );
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _app(
          TabLabelBuilder(
            animation: c,
            index: 0,
            child: const Text('c'),
            builder: (_, double p, Widget? child) =>
                Row(children: <Widget>[Text('p=$p'), child!]),
          ),
        ),
      );
      expect(find.text('p=1.0'), findsOneWidget);
      c.value = 0.5;
      await tester.pump();
      expect(find.text('p=0.5'), findsOneWidget);
      expect(find.text('c'), findsOneWidget);
    });

    testWidgets('opacity and cross-fade follow the selection', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          const Column(
            children: <Widget>[
              TabLabelOpacity(
                animation: AlwaysStoppedAnimation<double>(1),
                index: 0,
                unselectedOpacity: 0,
                child: Text('faded'),
              ),
              TabLabelCrossFade(
                animation: AlwaysStoppedAnimation<double>(0),
                index: 0,
                selectedChild: Text('filled'),
                child: Text('outlined'),
              ),
            ],
          ),
        ),
      );
      expect(find.bySemanticsLabel('faded'), findsOneWidget);
      expect(find.bySemanticsLabel('filled'), findsOneWidget);
      expect(find.bySemanticsLabel('outlined'), findsNothing);
      handle.dispose();
    });
  });

  group('AutoCenterTab', () {
    Future<double> offset(
      WidgetTester tester, {
      required double alignment,
      required bool reduced,
    }) async {
      final ScrollController scroll = ScrollController();
      addTearDown(scroll.dispose);
      final ValueNotifier<double> value = ValueNotifier<double>(0);
      addTearDown(value.dispose);
      final Animation<double> animation = _Listenable(value);
      await tester.pumpWidget(
        _app(
          MediaQuery(
            data: MediaQueryData(disableAnimations: reduced),
            child: SingleChildScrollView(
              controller: scroll,
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <Widget>[
                  for (int i = 0; i < 30; i++)
                    AutoCenterTab(
                      animation: animation,
                      index: i,
                      alignment: alignment,
                      child: const SizedBox(width: 100, height: 40),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      value.value = 15;
      await tester.pump();
      if (!reduced) await tester.pumpAndSettle();
      return scroll.offset;
    }

    testWidgets('alignment 0 puts the tab at the leading edge', (tester) async {
      expect(await offset(tester, alignment: 0, reduced: false), 1500);
    });

    testWidgets('reduced motion jumps', (tester) async {
      expect(await offset(tester, alignment: 0, reduced: true), 1500);
    });
  });

  group('SliverSwipeDetector', () {
    Widget detector({VoidCallback? onNext, double? minDistance}) =>
        _scroll(<Widget>[
          SliverSwipeDetector(
            onNext: onNext,
            minDistance: minDistance,
            sliver: _rows('a'),
          ),
        ]);

    testWidgets('a long slow drag counts with minDistance', (tester) async {
      int next = 0;
      Future<void> slowDrag() => tester.timedDrag(
        find.text('a 1'),
        const Offset(-200, 0),
        const Duration(seconds: 2),
      );
      await tester.pumpWidget(detector(onNext: () => next++));
      await slowDrag();
      expect(next, 0);
      await tester.pumpWidget(detector(onNext: () => next++, minDistance: 100));
      await slowDrag();
      expect(next, 1);
    });

    testWidgets('a trackpad swipe counts', (tester) async {
      int next = 0;
      await tester.pumpWidget(detector(onNext: () => next++, minDistance: 100));
      final TestGesture g = await tester.createGesture(
        kind: PointerDeviceKind.trackpad,
      );
      final Offset at = tester.getCenter(find.text('a 1'));
      await g.panZoomStart(at);
      for (int i = 1; i <= 10; i++) {
        await g.panZoomUpdate(
          at,
          pan: Offset(-20.0 * i, 0),
          timeStamp: Duration(milliseconds: 100 * i),
        );
      }
      await g.panZoomEnd(timeStamp: const Duration(seconds: 2));
      expect(next, 1);
    });

    testWidgets('with no callbacks, leaves drags to the parent', (
      tester,
    ) async {
      final PageController pages = PageController();
      addTearDown(pages.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: PageView(
            controller: pages,
            children: <Widget>[
              CustomScrollView(
                slivers: <Widget>[SliverSwipeDetector(sliver: _rows('a'))],
              ),
              const SizedBox(),
            ],
          ),
        ),
      );
      await tester.fling(find.text('a 1'), const Offset(-500, 0), 1000);
      await tester.pumpAndSettle();
      expect(pages.page, 1);
    });
  });

  testWidgets('riseFadeTransitionBuilder rises into place', (tester) async {
    Widget build(String name) => _scroll(<Widget>[
      SliverAnimatedSwitcher(
        transitionBuilder: SliverAnimatedSwitcher.riseFadeTransitionBuilder(
          distance: 100,
        ),
        child: _rows(name),
      ),
    ]);
    await tester.pumpWidget(build('a'));
    await tester.pumpWidget(build('b'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getTopLeft(find.text('b 0')).dy, closeTo(50, 1));
    await tester.tapAt(const Offset(10, 60));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('b 0')).dy, 0);
  });

  testWidgets('SliverTabStack builds lazily and keeps state', (tester) async {
    final List<int> built = <int>[];
    Widget build(int index) => MaterialApp(
      home: Material(
        child: CustomScrollView(
          slivers: <Widget>[
            SliverTabStack(
              index: index,
              itemCount: 3,
              itemBuilder: (_, int i) {
                built.add(i);
                return const SliverToBoxAdapter(child: TextField());
              },
            ),
          ],
        ),
      ),
    );
    await tester.pumpWidget(build(0));
    expect(built.toSet(), <int>{0});
    await tester.enterText(find.byType(TextField), 'kept');
    await tester.pumpWidget(build(1));
    expect(find.text('kept'), findsNothing);
    await tester.pumpWidget(build(0));
    expect(find.text('kept'), findsOneWidget);
    expect(built.toSet(), <int>{0, 1});
  });

  testWidgets('SliverTabStack leaves hidden lazy lists alone', (tester) async {
    final ScrollController scroll = ScrollController();
    addTearDown(scroll.dispose);
    final List<int> hiddenBuilds = <int>[];
    Widget build(int index) => MaterialApp(
      home: Material(
        child: CustomScrollView(
          controller: scroll,
          slivers: <Widget>[
            SliverTabStack(
              index: index,
              itemCount: 2,
              itemBuilder: (_, int tab) => SliverList.builder(
                itemCount: 200,
                itemBuilder: (_, int i) {
                  if (tab == 0) hiddenBuilds.add(i);
                  return SizedBox(height: 50, child: TextField(key: Key('$i')));
                },
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pumpWidget(build(0));
    await tester.enterText(find.byKey(const Key('0')), 'kept');
    await tester.pumpWidget(build(1));
    hiddenBuilds.clear();
    scroll.jumpTo(3000);
    await tester.pump();
    expect(hiddenBuilds, isEmpty);
    scroll.jumpTo(0);
    await tester.pump();
    await tester.pumpWidget(build(0));
    expect(find.text('kept'), findsOneWidget);
  });

  testWidgets('SliverTabStack shows what changed while a tab was hidden', (
    tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    final ValueNotifier<double> height = ValueNotifier<double>(50);
    addTearDown(height.dispose);
    Widget build(int index) => _scroll(<Widget>[
      SliverTabStack(
        index: index,
        itemCount: 2,
        itemBuilder: (_, int tab) => SliverToBoxAdapter(
          child: ValueListenableBuilder<double>(
            valueListenable: height,
            builder: (_, double h, _) =>
                SizedBox(height: h, child: Text('tab $tab $h')),
          ),
        ),
      ),
      const SliverToBoxAdapter(child: Text('below')),
    ]);
    await tester.pumpWidget(build(0));
    await tester.pumpWidget(build(1));
    height.value = 200;
    await tester.pump();
    expect(find.bySemanticsLabel('tab 0 200.0'), findsNothing);
    await tester.pumpWidget(build(0));
    expect(find.bySemanticsLabel('tab 0 200.0'), findsOneWidget);
    expect(find.bySemanticsLabel('tab 1 200.0'), findsNothing);
    expect(tester.getTopLeft(find.text('below')).dy, 200);
    expect(tester.takeException(), isNull);
    handle.dispose();
  });

  testWidgets('AutoCenterTab follows a changed alignment', (tester) async {
    final ScrollController scroll = ScrollController();
    addTearDown(scroll.dispose);
    Widget build(double alignment) => _app(
      SingleChildScrollView(
        controller: scroll,
        scrollDirection: Axis.horizontal,
        child: Row(
          children: <Widget>[
            for (int i = 0; i < 30; i++)
              AutoCenterTab(
                animation: const AlwaysStoppedAnimation<double>(15),
                index: i,
                alignment: alignment,
                child: const SizedBox(width: 100, height: 40),
              ),
          ],
        ),
      ),
    );
    await tester.pumpWidget(build(0));
    await tester.pumpAndSettle();
    expect(scroll.offset, 1500);
    await tester.pumpWidget(build(1));
    await tester.pumpAndSettle();
    expect(scroll.offset, 1600 - 800);
  });

  testWidgets('TabScrollMemory restores each tab below the header', (
    tester,
  ) async {
    final ScrollController scroll = ScrollController();
    addTearDown(scroll.dispose);
    final TabScrollMemory memory = TabScrollMemory(scroll, headerExtent: 100);
    Future<void> show(int tab) async {
      memory.switchTo(tab);
      await tester.pumpWidget(
        _scroll(<Widget>[_rows('t$tab')], controller: scroll),
      );
    }

    await show(0);
    scroll.jumpTo(50);
    await show(1);
    expect(scroll.offset, 50, reason: 'header still showing');
    scroll.jumpTo(700);
    await show(0);
    expect(scroll.offset, 100);
    scroll.jumpTo(300);
    await show(1);
    expect(scroll.offset, 700);
    memory.switchTo(0);
    memory.switchTo(2);
    await tester.pump();
    memory.switchTo(0);
    await tester.pump();
    expect(scroll.offset, 300, reason: 'two switches in one frame');
    memory.clear();
    await show(1);
    expect(scroll.offset, 100);
    expect(memory.index, 1);
  });
}

class _Listenable extends Animation<double> {
  _Listenable(this.notifier);

  final ValueNotifier<double> notifier;

  @override
  double get value => notifier.value;

  @override
  AnimationStatus get status => AnimationStatus.completed;

  @override
  void addListener(VoidCallback listener) => notifier.addListener(listener);

  @override
  void removeListener(VoidCallback listener) =>
      notifier.removeListener(listener);

  @override
  void addStatusListener(AnimationStatusListener listener) {}

  @override
  void removeStatusListener(AnimationStatusListener listener) {}
}
