import 'package:deen/features/quran/quran_repository.dart';
import 'package:deen/features/quran/tajweed.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('parseTajweed', () {
    test('بيحافظ على النص ويلوّن القاعدة', () {
      final List<TajweedRun> runs = parseTajweed(
        'بِسْمِ <tajweed class=ham_wasl>ٱ</tajweed>للَّهِ',
      );
      expect(
        runs.map((TajweedRun r) => r.text).join(),
        'بِسْمِ ٱللَّهِ',
      );
      final TajweedRun coloured =
          runs.firstWhere((TajweedRun r) => r.rule != null);
      expect(coloured.text, 'ٱ');
      expect(coloured.rule!.id, 'ham_wasl');
    });

    test('رقم الآية اللي جوه span بيتشال', () {
      final List<TajweedRun> runs = parseTajweed(
        'ٱلْحَمْدُ لِلَّهِ <span class=end>٢</span>',
      );
      expect(runs.map((TajweedRun r) => r.text).join().trim(), 'ٱلْحَمْدُ لِلَّهِ');
    });

    test('كلاس مش معروف بيسيب النص من غير لون', () {
      final List<TajweedRun> runs = parseTajweed(
        '<tajweed class=unknown_rule>نَّ</tajweed>ا',
      );
      expect(runs.map((TajweedRun r) => r.text).join(), 'نَّا');
      expect(runs.every((TajweedRun r) => r.rule == null), isTrue);
    });

    test('وسوم متداخلة ومقطعة مبتضيّعش حرف', () {
      const String markup = '<tajweed class=ghunnah>نَّ</tajweed>'
          '<tajweed class=qalaqah>ق</tajweed>'
          '<span class=end>٣</span>';
      final String joined =
          parseTajweed(markup).map((TajweedRun r) => r.text).join();
      expect(joined, 'نَّق');
    });
  });

  group('tajweedWords', () {
    test('الكلمة كلها span واحد والقاعدة من حروفها', () {
      final List<TajweedWord> words = tajweedWords(
        'بِسْمِ <tajweed class=ham_wasl>ٱ</tajweed>للَّهِ '
        '<tajweed class=ghunnah>نَّ</tajweed>ارٌ',
      );
      final List<String> texts =
          words.map((TajweedWord w) => w.text).toList();
      expect(texts.join(), 'بِسْمِ ٱللَّهِ نَّارٌ');
      final TajweedWord allah =
          words.firstWhere((TajweedWord w) => w.text == 'ٱللَّهِ');
      // همزة الوصل لوحدها ما بتلوّنش الكلمة.
      expect(allah.rule, isNull);
      final TajweedWord nar = words.firstWhere((TajweedWord w) => w.text == 'نَّارٌ');
      expect(nar.rule!.id, 'ghunnah');
    });

    test('المسافات بتتحفظ زي ما هي', () {
      final List<TajweedWord> words = tajweedWords('ا ب');
      expect(words.map((TajweedWord w) => w.text).join(), 'ا ب');
    });
  });

  group('نص التجويد', () {
    test('٦٢٣٦ آية وكل سورة بعدد آيات الفهرس', () async {
      final TajweedText text = await TajweedText.load();
      expect(text.ayahCount, 6236);
      final QuranRepository repository = QuranRepository();
      await repository.load();
      final Map<int, int> expected = <int, int>{
        for (final SurahMeta meta in repository.surahs) meta.index: meta.ayas,
      };
      expect(expected.length, 114);
      expect(text.mismatchedSurahs(expected), isEmpty);
    });

    test('أول آية من الفاتحة فيها وسوم تجويد فعلية', () async {
      final TajweedText text = await TajweedText.load();
      final String? markup = text.markup(1, 1);
      expect(markup, isNotNull);
      expect(markup, contains('<tajweed class='));
      final String joined =
          parseTajweed(markup!).map((TajweedRun r) => r.text).join();
      expect(joined.contains('<'), isFalse);
      expect(joined, contains('بِسْمِ'));
    });
  });
}
