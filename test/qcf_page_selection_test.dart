// اختيار مسار الصفحة: صفحة ليها خط QCF ونص مشفّر بتترسم بالتركيب، وصفحة
// ملهاش أصول بترجع لصورة الصفحة. الاختيار ده كان مستخبي في ثابت
// `pageImagesAvailable = true` وفي fallback صامت، فمحدش كان يقدر يشوفه.
//
// الصفحة ١ عندها أصولها، فبتترسم. الصفحة ٢ لسه من غير خط، فبتقع على الصورة.

import 'dart:io';

import 'package:deen/features/quran/mushaf_page_composition.dart';
import 'package:deen/features/quran/qcf_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _FileAssetBundle extends CachingAssetBundle {
  _FileAssetBundle(this.root);

  final String root;

  @override
  Future<ByteData> load(String key) async {
    final File file = File('$root/$key');
    if (!file.existsSync()) {
      throw FlutterError('asset not found: $key');
    }
    return ByteData.view(file.readAsBytesSync().buffer);
  }
}

Future<void> _pump(WidgetTester tester, int page) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: QcfMushafPage(
          pageNumber: page,
          source: AssetQcfPageSource(
            bundle: _FileAssetBundle('build/unit_test_assets'),
          ),
          fallback: const Text('صورة الصفحة'),
        ),
      ),
    ),
  );
  for (int i = 0; i < 6; i++) {
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump();
  }
}

void main() {
  testWidgets('الصفحة ١ بتترسم بالتركيب', (WidgetTester tester) async {
    await _pump(tester, 1);
    expect(find.byType(MushafPageComposition), findsOneWidget,
        reason: 'الصفحة ١ عندها خط ونص، لازم تترسم مش تقع على الصورة');
    expect(find.text('صورة الصفحة'), findsNothing);
  });

  testWidgets('الصفحة ٢ بتقع على صورة الصفحة', (WidgetTester tester) async {
    await _pump(tester, 2);
    expect(find.text('صورة الصفحة'), findsOneWidget,
        reason: 'الصفحة ٢ من غير خط QCF، لازم تفضل على الصورة');
    expect(find.byType(MushafPageComposition), findsNothing);
  });
}
