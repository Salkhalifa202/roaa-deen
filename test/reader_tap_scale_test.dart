// اللمسة على الصفحة مسموح تخفي الأشرطة، ومش مسموح تغيّر مقاس الصفحة.
// المستخدم قال بالحرف: «عند الضغط على الصفحة بتصغر الايات».

import 'dart:io';

import 'package:deen/core/storage.dart';
import 'package:deen/features/quran/mushaf_page_composition.dart';
import 'package:deen/features/quran/quran_repository.dart';
import 'package:deen/features/quran/surah_reader_screen.dart';
import 'package:deen/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FileBundle extends CachingAssetBundle {
  _FileBundle(this.root);

  final String root;

  @override
  Future<ByteData> load(String key) async {
    final File file = File('$root/$key');
    if (!file.existsSync()) throw FlutterError('asset not found: $key');
    return ByteData.view(file.readAsBytesSync().buffer);
  }
}

void main() {
  testWidgets('اللمسة مش بتغيّر مقاس الصفحة', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    tester.view.padding = const FakeViewPadding(top: 66);
    addTearDown(tester.view.reset);

    final _FileBundle bundle = _FileBundle('build/unit_test_assets');
    final QuranRepository repository = QuranRepository(bundle: bundle);
    await tester.runAsync(() => repository.load());
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: DefaultAssetBundle(
          bundle: bundle,
          child: SurahReaderScreen(repository: repository, surahIndex: 1),
        ),
      ),
    );
    for (int i = 0; i < 8; i++) {
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 250));
      });
      await tester.pump();
    }

    final Rect before = tester.getRect(find.byType(MushafPageComposition));
    await tester.tap(find.byType(MushafPageComposition));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final Rect after = tester.getRect(find.byType(MushafPageComposition));

    expect(after, before, reason: 'اللمسة غيّرت مقاس الصفحة: $before -> $after');
  });
}
