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
  group('track', () {
    const Color track = Color(0x33000000);

    test('draws nothing extra by default', () {
      expect(
        _paint(const LineTabIndicator(color: Color(0xFF000000))).rrects,
        hasLength(1),
      );
    });

    test('spans the tab beneath the bar, at the bar height', () {
      final _Canvas c = _paint(
        const LineTabIndicator(
          color: Color(0xFF000000),
          indicatorWidth: 20,
          strokeWidth: 4,
          trackColor: track,
          insets: EdgeInsets.symmetric(horizontal: 5),
        ),
      );
      expect(c.rrects, hasLength(2));
      expect(c.paints.first.color.toARGB32(), track.toARGB32());
      expect(c.rrects.first.outerRect, const Rect.fromLTWH(15, 36, 90, 4));
      expect(c.rrects.last.width, 20);
    });

    test('is part of equality, copyWith and lerp', () {
      const LineTabIndicator a = LineTabIndicator(color: Color(0xFF000000));
      final LineTabIndicator b = a.copyWith(trackColor: track);
      expect(a == b, isFalse);
      expect(LineTabIndicator.lerp(a, b, 1)!.trackColor, track);
    });
  });
}
