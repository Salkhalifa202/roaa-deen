import 'package:deen/features/quran/mushaf_page_images.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('مسار الصورة بيتبني من المصدر', () {
    expect(imagePathFor(1), 'assets/quran/pages/p001.png');
    expect(imagePathFor(2), 'assets/quran/pages/p002.png');
    expect(imagePathFor(350), 'assets/quran/pages/p350.png');
    expect(imagePathFor(604), 'assets/quran/pages/p604.png');
  });

  test('الصيغة بتتغيّر من غير ما نلمس حاجة تانية', () {
    expect(imagePathFor(2, extension: 'webp'), 'assets/quran/pages/p002.webp');
    expect(imagePathFor(2), 'assets/quran/pages/p002.png');
  });

  test('٦٠٤ مسار كلهم بنفس الشكل ومختلفين', () {
    final RegExp shape = RegExp(r'^assets/quran/pages/p\d{3}\.png$');
    final Set<String> paths = <String>{};
    for (int page = firstPage; page <= lastPage; page++) {
      final String path = imagePathFor(page);
      expect(shape.hasMatch(path), isTrue, reason: 'صفحة $page: $path');
      paths.add(path);
    }
    expect(paths.length, 604);
  });

  test('المقاس من مكان واحد، والمصدرين المرشّحين بنفس النسبة', () {
    expect(pageAspectRatio,
        closeTo(pageSource.width / pageSource.height, 1e-9));
    // نسبة المصحف المطبوع، مش مربّع ولا عريض.
    expect(pageAspectRatio, closeTo(0.627, 0.01));

    const MushafPageSource small = MushafPageSource(
      directory: 'assets/quran/pages',
      extension: 'png',
      width: 1035,
      height: 1650,
    );
    const MushafPageSource big = MushafPageSource(
      directory: 'assets/quran/pages',
      extension: 'webp',
      width: 1080,
      height: 1722,
    );
    expect(small.aspectRatio, closeTo(big.aspectRatio, 0.005));
    expect(small.pathFor(7), 'assets/quran/pages/p007.png');
    expect(big.pathFor(7), 'assets/quran/pages/p007.webp');
  });

  test('الصور لسه مش مفعّلة، فالتحميل المسبق مابيعملش حاجة', () {
    expect(pageImagesAvailable, isFalse);
  });

  testWidgets('الورق بيتحط تحت الصورة الشفافة', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MushafPageImage(pageNumber: 604, paper: Color(0xFF14181A)),
        ),
      ),
    );
    final Finder sheet = find
        .descendant(
          of: find.byType(MushafPageImage),
          matching: find.byType(DecoratedBox),
        )
        .first;
    final DecoratedBox box = tester.widget<DecoratedBox>(sheet);
    expect((box.decoration as BoxDecoration).color, const Color(0xFF14181A));
    tester.takeException();
  });

  testWidgets('صورة ناقصة بتطلع رسالة واضحة، مش شاشة بيضا', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: MushafPageImage(pageNumber: 604))),
    );
    // أول إطار: مؤشّر تحميل، مش فراغ أبيض.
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
