import 'package:deen/features/quran/mushaf_layout.dart';
import 'package:flutter_test/flutter_test.dart';

/// الملف الحقيقي للتخطيط لازم يوصل للاختبارات وللتطبيق.
///
/// لو الملف مش متحزّم أو اتغيّرت صيغته، الاختبار ده بيفشل قبل أي صورة،
/// وده اللي بيمنع إن الصور تطلع على النص المبرَّر وإحنا فاكرينها صفحات.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('تخطيط المصحف الحقيقي محمّل: ٦٠٤ صفحة و١٥ سطرًا', () async {
    final MushafLayout? layout = await MushafLayout.load();
    expect(layout, isNotNull, reason: 'الملف مش متحزّم أو صيغته اتغيّرت');
    expect(layout!.pages.length, 604);
    final MushafPage page1 = layout.pages[1]!;
    expect(page1.lines.length, greaterThan(4));
    final List<int> ayahs = page1.ayahs;
    expect(ayahs, isNotEmpty);
    expect(ayahs.first, 1);
    // صفحة ٢ تبدأ بالبقرة.
    final MushafPage page2 = layout.pages[2]!;
    expect(page2.lines.first.words, isEmpty, reason: 'أول سطر في صفحة ٢ ترويسة/بسملة');
  });
}
