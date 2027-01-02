import 'package:deen/features/quran/tafsir.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('stripHtml', () {
    test('بيحوّل الوسوم لفقرات', () {
      const String html = '<p>الأول</p><p>الثاني<br>سطر</p>';
      final String plain = TafsirRepository.stripHtml(html);
      expect(plain, contains('الأول'));
      expect(plain, contains('الثاني'));
      expect(plain, contains('سطر'));
      expect(plain.contains('<'), isFalse);
    });

    test('بيشيل وسوم span ويفك الكيانات', () {
      const String html = 'قال <span class="green">(الله)</span>&nbsp;تعالى &amp; سبحانه';
      final String plain = TafsirRepository.stripHtml(html);
      expect(plain.contains('span'), isFalse);
      expect(plain.contains('&nbsp;'), isFalse);
      expect(plain.contains('&amp;'), isFalse);
      expect(plain, contains('(الله)'));
    });

    test('الفراغات الزيادة بتتقلل', () {
      const String html = 'أ\n\n\n\nب';
      expect(TafsirRepository.stripHtml(html), 'أ\n\nب');
    });
  });

  test('forTest بيرجع النص المحقون', () async {
    final TafsirRepository repo = TafsirRepository.forTest(
      <String, String>{'16_2_255': 'نص'},
    );
    // الميسر بالمعرّف، مش أول القايمة: «المختصر» بقى أول واحد وله مسار تاني.
    final TafsirEdition muyassar = tafsirEditions
        .firstWhere((TafsirEdition e) => e.id == 16);
    expect(await repo.load(muyassar, 2, 255), 'نص');
    expect(await repo.load(muyassar, 2, 254), isNull);
  });

  test('forTest بيقول إن التفسير مش متاح', () async {
    final TafsirRepository repo = TafsirRepository.forTest(
      <String, String>{},
      unavailable: true,
    );
    expect(
      () => repo.load(
        tafsirEditions.firstWhere((TafsirEdition e) => e.id == 16),
        2,
        255,
      ),
      throwsA(isA<TafsirUnavailable>()),
    );
  });
}
