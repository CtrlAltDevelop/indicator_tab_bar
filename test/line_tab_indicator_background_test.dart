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

_Canvas _paint(LineTabIndicator i) {
  final _Canvas c = _Canvas();
  i.createBoxPainter().paint(
    c,
    const Offset(10, 0),
    const ImageConfiguration(size: Size(100, 40)),
  );
  return c;
}

void main() {
  group('background pill', () {
    const Color bg = Color(0x220000FF);

    test('draws nothing extra by default', () {
      final _Canvas c = _paint(
        const LineTabIndicator(color: Color(0xFF000000)),
      );
      expect(c.rrects, hasLength(1));
    });

    test('draws the pill first, over the inset tab rect', () {
      final _Canvas c = _paint(
        const LineTabIndicator(
          color: Color(0xFF000000),
          backgroundColor: bg,
          backgroundRadius: 8,
          backgroundInsets: EdgeInsets.all(4),
        ),
      );
      expect(c.rrects, hasLength(2));
      expect(c.paints.first.color.toARGB32(), bg.toARGB32());
      expect(
        c.rrects.first,
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(14, 4, 92, 32),
          const Radius.circular(8),
        ),
      );
    });

    test('lerps and compares by the new fields', () {
      const LineTabIndicator a = LineTabIndicator(color: Color(0xFF000000));
      const LineTabIndicator b = LineTabIndicator(
        color: Color(0xFF000000),
        backgroundColor: Color(0xFF00FF00),
        backgroundRadius: 10,
      );
      expect(a == b, isFalse);
      final LineTabIndicator mid = LineTabIndicator.lerp(a, b, 1)!;
      expect(mid.backgroundColor, b.backgroundColor);
      expect(mid.backgroundRadius, 10);
      expect(b.copyWith(backgroundRadius: 2).backgroundRadius, 2);
    });
  });
}
