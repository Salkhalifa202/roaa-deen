// الدوس على صفحة صورة حقيقية لازم يفتح آية، والآية لازم تكون من المنطقة اللي
// اتلمست: فوق في أول الصفحة، وتحت في آخرها. ده اللي بيثبت إن المسار
// متوصّل، وإن الخانات مش مقلوبة ولا مزحلقة.
import 'dart:io';

import 'package:deen/features/quran/mushaf_ayah_overlay.dart';
import 'package:deen/features/quran/mushaf_image_ayahs.dart';
import 'package:deen/features/quran/mushaf_layout.dart';
import 'package:deen/features/quran/mushaf_ready_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _FileBundle extends CachingAssetBundle {
  _FileBundle(this.root);

  final String root;

  @override
  Future<ByteData> load(String key) async {
    final File file = File('$root/$key');
    if (!file.existsSync()) throw StateError('asset not found: $key');
    return ByteData.view(file.readAsBytesSync().buffer);
  }
}

void main() {
  testWidgets('صفحة 3 صورة: الدوس فوق/وسط/تحت بيفتح آية من نفس المنطقة',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(500, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final _FileBundle bundle = _FileBundle('build/unit_test_assets');
    final MushafLayout layout =
        (await tester.runAsync<MushafLayout?>(() => MushafLayout.load(bundle)))!;
    final MushafTextBlocks blocks =
        (await tester.runAsync<MushafTextBlocks?>(
            () => MushafTextBlocks.load(bundle)))!;
    final MushafPagesMeta meta = (await tester.runAsync<MushafPagesMeta>(
        () => MushafPagesMeta.load(bundle: bundle)))!;
    final MushafBands bands = (await tester.runAsync<MushafBands>(
        () => MushafBands.load(bundle: bundle)))!;

    const int page = 3;
    final List<MushafAyahShape> shapes = MushafImageAyahs.shapes(
      page: page,
      layout: layout.pages[page]!,
      inkBox: blocks.boxFor(page)!,
    ).ayahs;
    expect(shapes, isNotEmpty, reason: 'صفحة ٣ لازم يكون لها خانات');

    final ImageProvider image = MemoryImage(
        File('assets/quran-pages-sample/p003.webp').readAsBytesSync());
    final List<MushafAyahShape> tapped = <MushafAyahShape>[];
    await tester.pumpWidget(MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Center(
          child: SizedBox(
            width: 400,
            height: 800,
            child: MushafReadyPage(
              pageNumber: page,
              meta: meta.of(page)!,
              imageOverride: image,
              bands: bands.of(page),
              bandsIndex: bands,
              shapes: shapes,
              onAyahTap: (MushafAyahShape? s) {
                if (s != null) tapped.add(s);
              },
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    final Rect box = tester.getRect(find.byType(MushafReadyPage));
    Future<int> tapAt(double dy) async {
      tapped.clear();
      await tester.tapAt(Offset(box.center.dx, box.top + box.height * dy));
      await tester.pump();
      expect(tapped, isNotEmpty, reason: 'الدوس عند $dy ما رجّعش آية');
      return tapped.first.ayah;
    }

    final int top = await tapAt(0.30);
    final int middle = await tapAt(0.55);
    final int bottom = await tapAt(0.80);
    expect(middle, greaterThanOrEqualTo(top));
    expect(bottom, greaterThan(middle),
        reason: 'الترتيب مقلوب: فوق=$top وسط=$middle تحت=$bottom');
    // اللي اتفتح لازم يكون آية موجودة فعلًا في الصفحة.
    final List<int> onPage = layout.pages[page]!.ayahs;
    for (final int a in <int>[top, middle, bottom]) {
      expect(onPage.contains(a), isTrue, reason: 'آية $a مش في الصفحة');
    }
  });
}
