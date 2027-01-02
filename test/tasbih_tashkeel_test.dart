import 'dart:convert';
import 'dart:io';

import 'package:deen/features/tasbih/tasbih_dhikr_library.dart';
import 'package:flutter_test/flutter_test.dart';

/// تشكيل نصوص المسبحة: كل ذكر لازم يكون مشكّل، والمصدر هو مجموعة
/// HisnElMuslim المشكّلة اللي التطبيق بيعتمد عليها في الأذكار.
final RegExp _diacritic = RegExp(r'[\u0610-\u061a\u064b-\u065f\u0670\u06d6-\u06ed]');

String _strip(String s) => s
    .replaceAll(_diacritic, '')
    .replaceAll(RegExp(r'[،.؛:()«»" ]'), '');

void main() {
  test('كل ذكر في مكتبة المسبحة مشكّل', () {
    for (final TasbihDhikr dhikr in tasbihLibrary) {
      final int marks = _diacritic.allMatches(dhikr.text).length;
      expect(
        marks,
        greaterThan(0),
        reason: '«${dhikr.text}» من غير أي حركة',
      );
      // الحد ٠٫٦: العربية مش بتحط حركة على كل حرف (سكون وحروف مد)، 
      // فالنسبة الطبيعية ٠٫٦–٠٫٨. الحارس الحقيقي هو اختبار المصدر اللي تحت.
      final int letters = dhikr.text.replaceAll(_diacritic, '').length;
      expect(
        marks / letters,
        greaterThan(0.6),
        reason: '«${dhikr.text}» تشكيله ناقص ($marks حركة على $letters حرف)',
      );
    }
  });

  test('كل ذكر موجود بنفس الحروف في مصدر الأذكار المشكّل', () {
    final Map<String, dynamic> book =
        (jsonDecode(File('assets/data/adhkar.json').readAsStringSync()) as Map)
            .cast<String, dynamic>();
    final StringBuffer corpus = StringBuffer();
    void walk(Object? node) {
      if (node is Map) {
        for (final Object? v in node.values) {
          walk(v);
        }
      } else if (node is List) {
        for (final Object? v in node) {
          walk(v);
        }
      } else if (node is String && node.length > 4) {
        corpus.write('${_strip(node)}|');
      }
    }

    walk(book);
    final String all = corpus.toString();
    for (final TasbihDhikr dhikr in tasbihLibrary) {
      expect(
        all.contains(_strip(dhikr.text)),
        isTrue,
        reason: '«${dhikr.text}» مش موجود في مصدر الأذكار — '
            'يعني التشكيل مش منقول من المصدر',
      );
    }
  });
}
