import 'package:deen/features/quran/mushaf_page_images.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('مسار الصورة بيتبني من المصدر', () {
    expect(imagePathFor(1), 'assets/quran-pages-tajweed/light/p001.png');
    expect(imagePathFor(2), 'assets/quran-pages-tajweed/light/p002.png');
    expect(imagePathFor(350), 'assets/quran-pages-tajweed/light/p350.png');
    expect(imagePathFor(604), 'assets/quran-pages-tajweed/light/p604.png');
  });

  test('الصيغة بتتغيّر من غير ما نلمس حاجة تانية', () {
    expect(imagePathFor(2, extension: 'webp'),
        'assets/quran-pages-tajweed/light/p002.webp');
    expect(imagePathFor(2), 'assets/quran-pages-tajweed/light/p002.png');
  });

  test('٦٠٤ مسار كلهم بنفس الشكل ومختلفين', () {
    final RegExp shape =
        RegExp(r'^assets/quran-pages-tajweed/light/p\d{3}\.png$');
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
    // الإصدار الجديد: ورقة واحدة ١٠٨٠×٢١٦٠ لكل الصفحات، فالنسبة ٠٫٥.
    expect(pageAspectRatio, closeTo(0.5, 0.01));

    // كل الصفحات بنفس النسبة، حتى الفاتحة وبداية البقرة (بتتوسّط على نفس
    // الورقة بدل ما تتقصّ على خانة النص).
    for (final int page in <int>[1, 2, 3, 604]) {
      expect(pageAspect(page), kPageAspect, reason: 'صفحة $page');
    }

    const MushafPageSource small = MushafPageSource(
      directory: 'assets/quran-pages-tajweed/light',
      extension: 'png',
      width: 1080,
      height: 1609,
    );
    const MushafPageSource big = MushafPageSource(
      directory: 'assets/quran-pages-tajweed/light',
      extension: 'webp',
      width: 1080,
      height: 1609,
    );
    expect(small.aspectRatio, closeTo(big.aspectRatio, 0.005));
    expect(small.pathFor(7), 'assets/quran-pages-tajweed/light/p007.png');
    expect(big.pathFor(7), 'assets/quran-pages-tajweed/light/p007.webp');
  });

  test('الصور مفعّلة ومضافة في pubspec', () {
    expect(pageImagesAvailable, isTrue);
    expect(pageSource.directory, nightPageSource.directory);
    expect(imagePathFor(5, brightness: Brightness.dark), imagePathFor(5));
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
      const MaterialApp(
        home: Scaffold(
          body: MushafPageImage(
            pageNumber: 604,
            path: 'assets/quran-pages-tajweed/light/p999.webp',
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 80));
    });
    await tester.pump();
    // الخطأ متوقّع (الأصل مش موجود)، والعارض بيحوله لرسالة.
    tester.takeException();
    expect(find.textContaining('الصورة غير موجودة'), findsOneWidget);
  });
}
