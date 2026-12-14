import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indicator_tab_bar/indicator_tab_bar.dart';

Future<double> _scaleAt(WidgetTester tester, double value, int index) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: TabLabelScale(
        animation: AlwaysStoppedAnimation<double>(value),
        index: index,
        selectedScale: 1.5,
        child: const SizedBox(width: 10, height: 10),
      ),
    ),
  );
  return tester
      .widget<Transform>(find.byType(Transform))
      .transform
      .getMaxScaleOnAxis();
}

void main() {
  group('TabLabelScale', () {
    testWidgets('is full size when selected', (t) async {
      expect(await _scaleAt(t, 1, 1), closeTo(1.5, 1e-9));
    });

    testWidgets('is unscaled away from the tab', (t) async {
      expect(await _scaleAt(t, 0, 2), closeTo(1.0, 1e-9));
    });

    testWidgets('grows part way between tabs', (t) async {
      expect(await _scaleAt(t, 0.5, 0), closeTo(1.25, 1e-9));
    });

    test('rejects a non-positive scale', () {
      expect(
        () => TabLabelScale(
          animation: const AlwaysStoppedAnimation<double>(0),
          index: 0,
          selectedScale: 0,
          child: const SizedBox(),
        ),
        throwsAssertionError,
      );
    });
  });
}
