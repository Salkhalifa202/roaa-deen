import 'dart:convert';
import 'dart:io';

import 'package:deen/features/tools/sujud_sahw_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('بيانات سجود السهو', () {
    late Map<String, dynamic> root;

    setUpAll(() {
      root = jsonDecode(File('assets/data/sujud.json').readAsStringSync())
          as Map<String, dynamic>;
    });

    test('المصدر والطبعة مكتوبين', () {
      final Map<String, dynamic> meta =
          (root['meta'] as Map).cast<String, dynamic>();
      expect(meta['book'], contains('المقنع'));
      expect(meta['edition'], contains('التركي'));
      expect(meta['basis'], contains('الملك العام'));
    });

    test('كل كارت عنده عنوان ونص وصفحة مطبوعة', () {
      final List<dynamic> cards = root['cards'] as List<dynamic>;
      expect(cards, isNotEmpty);
      for (final dynamic item in cards) {
        final SujudCard? card =
            SujudCard.fromJson((item as Map).cast<String, dynamic>());
        expect(card, isNotNull, reason: 'كارت ناقص: $item');
        expect(card!.page, greaterThan(50));
        expect(card.text.length, greaterThan(20));
      }
    });

    test('النص مش متغيّر: أول كارت هو نص المقنع في العمد', () {
      final List<dynamic> cards = root['cards'] as List<dynamic>;
      final SujudCard first =
          SujudCard.fromJson((cards.first as Map).cast<String, dynamic>())!;
      expect(first.title, 'متى يُشرع');
      expect(first.text, startsWith('ولا يشرع في العمد'));
      expect(first.page, 54);
    });

    test('كارت بلا صفحة بيترفض بدل ما يتعرض من غير مصدر', () {
      expect(SujudCard.fromJson(<String, dynamic>{'title': 'x', 'text': 'y'}), isNull);
    });
  });
}
