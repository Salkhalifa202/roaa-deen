import 'dart:convert';
import 'dart:io';

import 'package:deen/core/arabic_text.dart';
import 'package:deen/features/tools/sunan_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('بيانات السنن المهجورة', () {
    late Map<String, dynamic> root;

    setUpAll(() {
      root = jsonDecode(File('assets/data/sunan.json').readAsStringSync())
          as Map<String, dynamic>;
    });

    test('كل سنة ليها نص ورقم حديث وطبعة', () {
      final List<dynamic> items = root['items'] as List<dynamic>;
      expect(items.length, greaterThanOrEqualTo(10));
      for (final dynamic raw in items) {
        final Sunnah? item =
            Sunnah.fromJson((raw as Map).cast<String, dynamic>());
        expect(item, isNotNull, reason: 'سنة ناقصة: $raw');
        expect(item!.number, isNotEmpty);
        expect(item.page, greaterThan(0));
        expect(item.volume, greaterThan(0));
        expect(item.edition, contains('السلطانية'));
        expect(item.matn.length, greaterThan(20));
      }
    });

    test('السواك أول سنة ورقمها ٢٤٥ كما في المطبوع', () {
      final List<dynamic> items = root['items'] as List<dynamic>;
      final Sunnah first =
          Sunnah.fromJson((items.first as Map).cast<String, dynamic>())!;
      expect(first.title, 'السواك عند القيام من الليل');
      expect(first.number, '٢٤٥');
      expect(first.page, 58);
      // المقارنة على النص من غير تشكيل: التشكيل في المطبوع ممكن يختلف في
      // موضع الشدّة عن اللي بيتكتب في الاختبار، والمقصود هو الكلمة نفسها.
      expect(stripDiacritics(first.matn), contains('يشوص'));
      expect(stripDiacritics(first.matn), contains('بالسواك'));
    });

    test('سطر المصدر بيركّب الجزء والصفحة والرقم', () {
      const Sunnah item = Sunnah(
        title: 't',
        matn: 'm',
        collection: 'صحيح البخاري',
        edition: 'ط السلطانية',
        number: '٢٤٥',
        volume: 1,
        page: 58,
      );
      expect(item.reference, contains('ج١'));
      expect(item.reference, contains('ص٥٨'));
      expect(item.reference, contains('٢٤٥'));
    });

    test('حديث بلا رقم بيترفض', () {
      expect(Sunnah.fromJson(<String, dynamic>{'title': 't', 'matn': 'm'}), isNull);
    });
  });
}
