import 'package:flutter_test/flutter_test.dart';
import 'package:indicator_tab_bar/indicator_tab_bar.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('label effects rebuild only while their proximity changes', (
    tester,
  ) async {
    final animation = AnimationController(vsync: tester, upperBound: 10);
    addTearDown(animation.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Column(
          children: <Widget>[
            TabLabelColor(
              animation: animation,
              index: 5,
              selectedColor: const Color(0xFFFF0000),
              unselectedColor: const Color(0xFF0000FF),
              child: const Text('color'),
            ),
            TabLabelScale(
              animation: animation,
              index: 5,
              child: const Text('scale'),
            ),
          ],
        ),
      ),
    );
    IconTheme theme() => tester.widget(
      find
          .ancestor(of: find.text('color'), matching: find.byType(IconTheme))
          .first,
    );
    Transform scale() => tester.widget(find.byType(Transform).last);
    final color = theme();
    final transform = scale();

    animation.value = 2; // still more than a tab away
    await tester.pump();
    expect(theme(), same(color));
    expect(scale(), same(transform));

    animation.value = 4.5;
    await tester.pump();
    expect(theme(), isNot(same(color)));
    expect(scale(), isNot(same(transform)));
  });
}
