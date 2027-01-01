import 'dart:convert';
import 'dart:io';

import 'package:deen/features/quran/mushaf_highlight.dart';
import 'package:deen/features/quran/mushaf_layout.dart';
import 'package:flutter_test/flutter_test.dart';

MushafPage _page(List<Object?> lines) => MushafPage(
      number: 3,
      lines: <MushafLine>[
        for (final Object? l in lines) MushafLine.fromCompact(l)!,
      ],
    );

void main() {
  group('صفوف الآية', () {
    test('آية في سطر واحد', () {
      final MushafPage page = _page(<Object?>[
        <Object?>['أ', <Object?>['ب', 1]],
        <Object?>['ج', <Object?>['د', 2]],
      ]);
      expect(rowsForAyah(page, 1), (first: 0, last: 0));
      // الآية ١ خلصت عند آخر كلمة في سطرها، فالآية ٢ بتبدأ من السطر اللي بعده.
      expect(rowsForAyah(page, 2), (first: 1, last: 1));
    });

    test('آية بتاخد تلات سطور', () {
      final MushafPage page = _page(<Object?>[
        <Object?>['أ', <Object?>['ب', 1]],
        <Object?>['ج'],
        <Object?>['د'],
        <Object?>['هـ', <Object?>['و', 2]],
      ]);
      expect(rowsForAyah(page, 2), (first: 1, last: 3));
    });

    test('آية بتشارك سطر مع اللي قبلها، والسطر بيتظلّل كله', () {
      final MushafPage page = _page(<Object?>[
        <Object?>['أ', <Object?>['ب', 1], 'ج'],
        <Object?>['د', <Object?>['هـ', 2]],
      ]);
      // الآية ١ ما خلصتش آخر السطر، فسطرها مشترك والآية ٢ بتضمّه.
      expect(rowsForAyah(page, 2), (first: 0, last: 1));
    });

    test('آية مش في الصفحة بترجع null', () {
      final MushafPage page = _page(<Object?>[
        <Object?>['أ', <Object?>['ب', 1]],
      ]);
      expect(rowsForAyah(page, 9), isNull);
    });
  });

  group('ملف الصفوف المقيس', () {
    test('الملف فيه ٦٠٤ صفحة، صفوفها تصاعدية وكلها على الكانفس', () {
      final Map<String, Object?> data = jsonDecodeFile(
        'assets/data/mushaf_lines.json',
      )! as Map<String, Object?>;
      final Map<String, Object?> pages = data['pages']! as Map<String, Object?>;
      expect(pages.length, 604);
      for (final MapEntry<String, Object?> e in pages.entries) {
        final Map<String, Object?> v = e.value! as Map<String, Object?>;
        final List<Object?> rows = v['rows']! as List<Object?>;
        expect(rows.length, greaterThanOrEqualTo(5), reason: 'صفحة ${e.key}');
        double prev = -1;
        for (final Object? r in rows) {
          final List<Object?> pair = r! as List<Object?>;
          final double top = (pair[0]! as num).toDouble();
          final double bottom = (pair[1]! as num).toDouble();
          expect(top, greaterThanOrEqualTo(prev), reason: 'صفحة ${e.key}');
          expect(bottom, greaterThan(top));
          expect(bottom, lessThanOrEqualTo(1609));
          prev = bottom;
        }
      }
    });

    test('القياس الأكيد بيغطي أغلب الصفحات، والتقديري محدود', () {
      final Map<String, Object?> data =
          jsonDecodeFile('assets/data/mushaf_lines.json')! as Map<String, Object?>;
      final Map<String, Object?> pages = data['pages']! as Map<String, Object?>;
      final int exact = pages.values
          .map((Object? v) => (v! as Map<String, Object?>)['exact'])
          .where((Object? v) => v == true)
          .length;
      expect(exact, greaterThan(560), reason: 'الصفحات المقيسة أكيد');
    });
  });
}

Object? jsonDecodeFile(String path) =>
    jsonDecode(File(path).readAsStringSync());
