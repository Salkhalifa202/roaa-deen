import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:deen/features/quran/mushaf_ornament.dart';

void main() {
  group('اسم السورة في خط QUL', () {
    test('الكود اسم الوصلة surahNNN بثلاث خانات', () {
      expect(surahNameGlyph(1), 'surah001');
      expect(surahNameGlyph(18), 'surah018');
      expect(surahNameGlyph(102), 'surah102');
      expect(surahNameGlyph(114), 'surah114');
    });
  });

  group('وحدات الإطار', () {
    test('الوحدات على الحواف الأربعة وكلها جوه المستطيل', () {
      const Rect rect = Rect.fromLTWH(0, 0, 400, 600);
      final List<Offset> units = edgeUnits(
        rect,
        inset: 8,
        spacing: 20,
        skip: 24,
      );
      expect(units, isNotEmpty);
      for (final Offset o in units) {
        expect(o.dx, greaterThanOrEqualTo(0));
        expect(o.dx, lessThanOrEqualTo(400));
        expect(o.dy, greaterThanOrEqualTo(0));
        expect(o.dy, lessThanOrEqualTo(600));
      }
      // فوق وتحت على نفس الإحداثيات الأفقية.
      final int top = units.where((Offset o) => o.dy == 8).length;
      final int bottom = units.where((Offset o) => o.dy == 592).length;
      expect(top, bottom);
      expect(top, greaterThan(10));
    });

    test('المسافة صفر بترجّع قايمة فاضية بدل ما تلفّ', () {
      expect(
        edgeUnits(const Rect.fromLTWH(0, 0, 100, 100), inset: 4, spacing: 0),
        isEmpty,
      );
    });

    test('التباعد الأكبر بيقلّل عدد الوحدات', () {
      const Rect rect = Rect.fromLTWH(0, 0, 400, 600);
      final int many =
          edgeUnits(rect, inset: 8, spacing: 10, skip: 20).length;
      final int few = edgeUnits(rect, inset: 8, spacing: 40, skip: 20).length;
      expect(many, greaterThan(few));
    });
  });

  group('زخرفة رقم الآية', () {
    test('مسار الوردة جوه نصف القطر ومقفول', () {
      const Offset center = Offset(50, 50);
      const double radius = 20;
      final Path path = rosettePath(center, radius);
      final Rect bounds = path.getBounds();
      expect(bounds.left, greaterThanOrEqualTo(center.dx - radius - 0.01));
      expect(bounds.right, lessThanOrEqualTo(center.dx + radius + 0.01));
      expect(bounds.top, greaterThanOrEqualTo(center.dy - radius - 0.01));
      expect(bounds.bottom, lessThanOrEqualTo(center.dy + radius + 0.01));
      expect(path.contains(center), isTrue);
    });

    test('عدد البتلات بيغيّر شكل المسار', () {
      // المستطيل المحيط واحد في الحالتين (دواير بنفس نصف القطر)، فالمقارنة
      // لازم تكون على نقطة بعينها: عند ٤٥° الوردة التمانية عندها قمة بتلة
      // والاتناشر عندها قاع، فالنقطة اللي على نصف قطر ٩ جوه الأولى وبرّه
      // التانية.
      const Offset center = Offset(10, 10);
      final Path eight = rosettePath(center, 10);
      final Path twelve = rosettePath(center, 10, petals: 12);
      final Offset probe = center +
          const Offset(0.7071067811865476, 0.7071067811865476) * 9.0;
      expect(eight.contains(probe), isTrue);
      expect(twelve.contains(probe), isFalse);
    });

    test('المعيّن متمركز حول نقطته', () {
      final Path path = diamondPath(const Offset(30, 40), 5);
      final Rect bounds = path.getBounds();
      expect(bounds.center.dx, closeTo(30, 0.01));
      expect(bounds.center.dy, closeTo(40, 0.01));
      expect(bounds.width, closeTo(10, 0.01));
      expect(bounds.height, closeTo(10, 0.01));
    });
  });
}
