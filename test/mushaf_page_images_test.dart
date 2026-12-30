import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:deen/features/quran/mushaf_page_images.dart';

void main() {
  test('مسار الصورة بيتبني من رقم الصفحة', () {
    expect(imagePathFor(1), 'assets/quran/pages/p001.png');
    expect(imagePathFor(2), 'assets/quran/pages/p002.png');
    expect(imagePathFor(350), 'assets/quran/pages/p350.png');
    expect(imagePathFor(604), 'assets/quran/pages/p604.png');
  });

  test('٦٠٤ صفحة كلها بمسارات مختلفة', () {
    final Set<String> paths = <String>{
      for (int p = firstPage; p <= lastPage; p++) imagePathFor(p),
    };
    expect(paths.length, 604);
  });

  test('التحميل المسبق مابيعملش حاجة والصورة مش متفعّلة', () async {
    expect(pageImagesAvailable, isFalse);
  });

  testWidgets('صورة ناقصة بتطلع رسالة واضحة، مش شاشة بيضا', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: MushafPageImage(pageNumber: 604))),
    );
    // أول إطار: مؤشّر تحميل على ورق، مش فراغ أبيض.
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 80));
    });
    await tester.pump();
    // الخطأ متوقّع (الأصل مش موجود)، والعارض بيحوله لرسالة.
    tester.takeException();
    expect(find.textContaining('الصورة مش موجودة'), findsOneWidget);
  });
}
