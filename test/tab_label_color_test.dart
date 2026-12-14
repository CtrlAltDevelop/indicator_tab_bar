import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indicator_tab_bar/indicator_tab_bar.dart';

const Color _on = Color(0xFFFF0000);
const Color _off = Color(0xFF0000FF);

Future<Color?> _colorAt(WidgetTester tester, double value, int index) async {
  Color? text;
  Color? icon;
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: TabLabelColor(
        animation: AlwaysStoppedAnimation<double>(value),
        index: index,
        selectedColor: _on,
        unselectedColor: _off,
        child: Builder(
          builder: (BuildContext context) {
            text = DefaultTextStyle.of(context).style.color;
            icon = IconTheme.of(context).color;
            return const SizedBox();
          },
        ),
      ),
    ),
  );
  expect(icon, text);
  return text;
}

void main() {
  group('TabLabelColor', () {
    test('tabProximity is 1 on the tab and 0 a tab or more away', () {
      expect(tabProximity(2, 2), 1);
      expect(tabProximity(2.5, 2), 0.5);
      expect(tabProximity(0, 3), 0);
    });

    testWidgets('uses the selected colour on the selected tab', (t) async {
      expect(await _colorAt(t, 1, 1), _on);
    });

    testWidgets('uses the unselected colour away from the tab', (t) async {
      expect(await _colorAt(t, 0, 2), _off);
    });

    testWidgets('blends half way between two tabs', (t) async {
      expect(await _colorAt(t, 0.5, 0), Color.lerp(_off, _on, 0.5));
    });
  });
}
