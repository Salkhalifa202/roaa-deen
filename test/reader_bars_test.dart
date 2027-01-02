// الشريطين على مقاس جهاز ضيق وواسع، نهار وليل.
//
// العيب اللي المستخدم صوّره كان أيقونات متزاحمة ومقصوصة في الشريط العلوي.
// الاختبار ده بيقيس اللي شافه: كل أيقونة جوه الشاشة بالكامل، ومفيش أيقونة
// زيادة في الشريط العلوي، والشريط السفلي خمسة أزرار بالظبط كل واحد شغال.
import 'dart:io';

import 'package:deen/core/storage.dart';
import 'package:deen/features/quran/mushaf_green_nav.dart';
import 'package:deen/features/quran/quran_repository.dart';
import 'package:deen/features/quran/surah_reader_screen.dart';
import 'package:deen/features/quran/mushaf_style.dart';
import 'package:deen/core/strings.dart';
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
    if (!file.existsSync()) throw StateError('asset not found: $key');
    return ByteData.view(file.readAsBytesSync().buffer);
  }
}

Future<void> _fonts() async {
  Future<void> load(String family, List<String> assets) async {
    final FontLoader loader = FontLoader(family);
    for (final String asset in assets) {
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }

  await load('Cairo', <String>['assets/fonts/Cairo-Regular.ttf']);
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _fonts();
  });

  for (final Size size in <Size>[const Size(1080, 2400), const Size(320, 640)]) {
    for (final Brightness brightness in Brightness.values) {
      testWidgets(
          'الشريط السفلي ${size.width.round()}px ${brightness.name}',
          (WidgetTester tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = size.width / 360;
        addTearDown(tester.view.reset);

        final List<String> fired = <String>[];
        await tester.pumpWidget(MaterialApp(
          theme: brightness == Brightness.dark ? AppTheme.dark() : AppTheme.light(),
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: MushafGreenNav(
                style: MushafStyle.emerald,
                pageNumber: 3,
                progress: 0.2,
                onPrevious: () => fired.add('prev'),
                onNext: () => fired.add('next'),
                onPlay: () => fired.add('listen'),
                onBookmark: () => fired.add('bookmark'),
                onPageJump: () => fired.add('pageJump'),
                onShare: () => fired.add('share'),
                onSurahIndex: () => fired.add('surahIndex'),
              ),
            ),
          ),
        ));
        await tester.pumpAndSettle();

        // خمسة أزرار بأسمائها، وكل واحد بيرجّع اللي اسمه.
        const List<String> labels = <String>[
          'استماع',
          'علامة',
          'انتقال إلى صفحة',
          'مشاركة',
          'فهرس السور',
        ];
        final Rect screen = Offset.zero & tester.view.physicalSize / tester.view.devicePixelRatio;
        for (final String label in labels) {
          final Finder icon = find.byTooltip(label);
          expect(icon, findsOneWidget, reason: 'زرار «$label» مش موجود');
          final Rect r = tester.getRect(icon);
          // جوه الشاشة بالكامل: أي قص هنا هو العيب اللي اتصوّر.
          expect(r.left, greaterThanOrEqualTo(screen.left - 0.5), reason: label);
          expect(r.right, lessThanOrEqualTo(screen.right + 0.5), reason: label);
          expect(r.top, greaterThanOrEqualTo(screen.top - 0.5), reason: label);
          expect(r.bottom, lessThanOrEqualTo(screen.bottom + 0.5), reason: label);
          await tester.tap(icon);
          await tester.pumpAndSettle();
        }
        expect(fired, <String>['listen', 'bookmark', 'pageJump', 'share', 'surahIndex']);
      });
    }
  }

  for (final Size size in <Size>[const Size(1080, 2400), const Size(320, 640)]) {
    testWidgets('الشريط العلوي ${size.width.round()}px: مفتاح واحد جوه الشاشة',
        (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      await AppStorage.init();
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = size.width / 360;
      addTearDown(tester.view.reset);

      final _FileBundle bundle = _FileBundle('build/unit_test_assets');
      final QuranRepository repository = QuranRepository(bundle: bundle);
      await tester.runAsync(() => repository.load());
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light(),
        home: DefaultAssetBundle(
          bundle: bundle,
          child: SurahReaderScreen(
            repository: repository,
            surahIndex: 1,
            startImmersive: false,
          ),
        ),
      ));
      for (int i = 0; i < 6; i++) {
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 200));
        });
        await tester.pump();
      }

      final Finder actions = find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(IconButton),
      );
      expect(actions, findsOneWidget,
          reason: 'الشريط العلوي لازم يكون فيه مفتاح واحد بس');
      final Rect r = tester.getRect(actions);
      final Rect screen =
          Offset.zero & (tester.view.physicalSize / tester.view.devicePixelRatio);
      expect(r.left, greaterThanOrEqualTo(screen.left - 0.5));
      expect(r.right, lessThanOrEqualTo(screen.right + 0.5),
          reason: 'المفتاح مقصوص من حافة الشاشة');
      expect(r.top, greaterThanOrEqualTo(screen.top - 0.5));

      // الورقة: كل خيار مكتوب باسمه، مش أيقونة.
      await tester.tap(actions);
      await tester.pumpAndSettle();
      expect(find.text(S.readerToneTitle), findsOneWidget);
      expect(find.text(S.textBigger), findsOneWidget);
      expect(find.text(S.textSmaller), findsOneWidget);
      expect(find.text(S.tajweedTitle), findsOneWidget);
      expect(find.text(S.tafsirTitle), findsOneWidget);
    });
  }
}
