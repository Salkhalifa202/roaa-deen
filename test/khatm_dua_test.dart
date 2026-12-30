import 'package:deen/features/khatma/khatm_dua.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('دعاء الختم: قواعد النسبة والدرجة', () {
    test('ما فيش نص بينسب للنبي ﷺ على إنه دعاء ختم', () {
      final String all = <String>[
        KhatmDua.headline,
        KhatmDua.headlineNote,
        KhatmDua.anasText,
        KhatmDua.anasSource,
        KhatmDua.anasNote,
        KhatmDua.mujahidText,
        KhatmDua.mujahidSource,
        KhatmDua.imamsNote,
        KhatmDua.suggestedTitle,
        KhatmDua.suggestedText,
        KhatmDua.suggestedSource,
        KhatmDua.suggestedGrading,
        KhatmDua.excludedNote,
      ].join('\n');
      // أي عبارة بتنسب الدعاء للنبي ﷺ ممنوعة
      expect(all.contains('دعا رسول الله عند الختم'), isFalse);
      // «سنة ثابتة» مسموح بيها بس منفية
      expect(all.contains('ومش سنة ثابتة'), isTrue);
      expect(all.contains('هي سنة ثابتة'), isFalse);
      // والتنبيه نفسه لازم يكون موجود
      expect(all.contains('لم يثبت'), isTrue);
    });

    test('الفعل الثابت بسنده، ومكتوب إنه موقوف', () {
      expect(KhatmDua.anasText.contains('جمع ولده وأهل بيته'), isTrue);
      expect(KhatmDua.anasSource.contains('الدارمي'), isTrue);
      expect(KhatmDua.anasSource.contains('٣٤٧٤'), isTrue);
      expect(KhatmDua.anasSource.contains('موقوف صحيح'), isTrue);
      expect(KhatmDua.anasNote.contains('موقوف'), isTrue);
    });

    test('الصيغة المشهورة «اللهم ارحمني بالقرآن» مش مطبوعة كنص دعاء', () {
      // بتتذكر بس للتنبيه إنها بلا إسناد، ومش معروضة كدعاء يتقال
      expect(KhatmDua.suggestedText.contains('ارحمني بالقرآن'), isFalse);
      expect(KhatmDua.headlineNote.contains('لا إسناد لها'), isTrue);
      // والنص نفسه مش مطبوع في التطبيق بأي شكل، ولا حتى جوه التنبيه
      expect(KhatmDua.headlineNote.contains('ارحمني بالقرآن'), isFalse);
      expect(KhatmDua.excludedNote.contains('ارحمني بالقرآن'), isFalse);
    });

    test('صيغة ابن مسعود بدرجتها واختلاف أهل العلم فيها', () {
      expect(KhatmDua.suggestedText.contains('رَبِيعَ قَلْبِي'), isTrue);
      expect(KhatmDua.suggestedSource.contains('٣٧١٢'), isTrue);
      expect(KhatmDua.suggestedGrading.contains('الألباني'), isTrue);
      expect(KhatmDua.suggestedGrading.contains('الأرنؤوط'), isTrue);
      expect(KhatmDua.suggestedGrading.contains('مختلف فيها'), isTrue);
    });

    test('الدعاء الطويل المنسوب لابن تيمية مستبعد ومذكور السبب', () {
      expect(KhatmDua.excludedNote.contains('ابن تيمية'), isTrue);
      expect(KhatmDua.excludedNote.contains('لا تثبت'), isTrue);
    });
  });
}
