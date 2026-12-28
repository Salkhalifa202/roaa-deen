import 'dart:convert';
import 'dart:io';

import 'package:deen/core/settings_controller.dart';
import 'package:deen/data/adhkar_repository.dart';
import 'package:deen/core/storage.dart';
import 'package:deen/core/tasbih_state.dart';
import 'package:deen/features/adhkar/adhkar_screen.dart';
import 'package:deen/features/home/home_screen.dart';
import 'package:deen/features/prayer/prayer_times_screen.dart';
import 'package:deen/features/adhkar/reader/dhikr_share_card.dart';
import 'package:deen/data/models.dart';
import 'package:deen/features/quran/quran_repository.dart';
import 'package:deen/features/quran/surah_reader_screen.dart';
import 'package:deen/features/tasbih/tasbih_screen.dart';
import 'package:deen/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// صور الشاشات (golden) بمقاس موبايل حقيقي: 1080×2400 بكسل عند 2.75x،
/// أي مساحة منطقية 393×873 — نفس مقاس جهاز حديث.
///
/// التشغيل:
///   flutter test --update-goldens test/golden_screens_test.dart
/// الصور تتكتب في test/goldens/.
const Size _physical = Size(1080, 2400);
const double _dpr = 2.75;

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> assets) async {
    final loader = FontLoader(family);
    for (final asset in assets) {
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }

  await load('Cairo', <String>[
    'assets/fonts/Cairo-Regular.ttf',
    'assets/fonts/Cairo-Medium.ttf',
    'assets/fonts/Cairo-SemiBold.ttf',
    'assets/fonts/Cairo-Bold.ttf',
  ]);
  await load('Amiri', <String>[
    'assets/fonts/Amiri-Regular.ttf',
    'assets/fonts/Amiri-Bold.ttf',
  ]);
  await load('AmiriQuran', <String>[
    'assets/fonts/AmiriQuran-Regular.ttf',
  ]);

  // خط أيقونات Material من داخل Flutter SDK (مش من أصول التطبيق).
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null) {
    final icons = File(
      '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
    if (icons.existsSync()) {
      final loader = FontLoader('MaterialIcons')
        ..addFont(Future<ByteData>.value(
          ByteData.view(icons.readAsBytesSync().buffer),
        ));
      await loader.load();
    }
  }
}

/// يقرأ الأصول من مجلد الاختبار على القرص، لأن تحميل الأصول عبر القناة
/// الافتراضية مش متاح جوه هارنس الاختبار.
class _FileAssetBundle extends CachingAssetBundle {
  _FileAssetBundle(this.root);

  final String root;

  @override
  Future<ByteData> load(String key) async {
    final file = File('$root/$key');
    if (!file.existsSync()) {
      throw FlutterError('asset not found: $key');
    }
    final bytes = file.readAsBytesSync();
    return ByteData.view(bytes.buffer);
  }
}

Widget _app({required Widget home, required Brightness brightness}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    themeMode:
        brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
    locale: const Locale('ar'),
    supportedLocales: const <Locale>[Locale('ar')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    builder: (context, child) => Directionality(
      textDirection: TextDirection.rtl,
      child: child ?? const SizedBox.shrink(),
    ),
    home: home,
  );
}

Future<void> _render(
  WidgetTester tester, {
  required Widget screen,
  required Brightness brightness,
  required String name,
}) async {
  tester.view.physicalSize = _physical;
  tester.view.devicePixelRatio = _dpr;
  addTearDown(tester.view.reset);

  final bundle = _FileAssetBundle('build/unit_test_assets');
  await tester.pumpWidget(
    DefaultAssetBundle(
      bundle: bundle,
      child: _app(home: screen, brightness: brightness),
    ),
  );

  // ملف الأذكار وصورة العلامة بيتحمّلوا من الأصول: لازم زمن حقيقي في الاختبار.
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));

  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}


/// بيرجّع (الذكر، عنوان القسم) لأقصر أو أطول ذكر عنده سطر مصدر،
/// من ملف الأذكار الحقيقي — عشان الكارت يتجرّب على مدى النصوص الفعلي.
Future<(Dhikr, String)> _cardSample({required bool shortest}) async {
  final bundle = _FileAssetBundle('build/unit_test_assets');
  final raw = await bundle.load('assets/data/adhkar.json');
  final json =
      jsonDecode(utf8.decode(raw.buffer.asUint8List())) as Map<String, dynamic>;
  Dhikr? best;
  String bestCategory = '';
  for (final category in (json['categories'] as List<dynamic>)) {
    final map = (category as Map).cast<String, dynamic>();
    for (final item in (map['items'] as List<dynamic>)) {
      final dhikr = Dhikr.fromJson((item as Map).cast<String, dynamic>());
      // «قصير» يعني ذكر قصير واقعي، مش أقصر سطر في الملف.
      if (dhikr.sourceLabel == null || dhikr.text.length < 80) continue;
      if (best == null ||
          (shortest
              ? dhikr.text.length < best.text.length
              : dhikr.text.length > best.text.length)) {
        best = dhikr;
        bestCategory = (map['title'] ?? '').toString();
      }
    }
  }
  // ignore: avoid_print
  print('card sample: ${best!.text.length} chars, id ${best.id}');
  return (best, bestCategory);
}

/// بيصوّر الكارت بمقاس الإخراج نفسه (1080×1350) عند 1x، فتكون الصورة 1:1.
Future<void> _renderCard(
  WidgetTester tester,
  Dhikr dhikr,
  String categoryTitle,
  String name,
) async {
  tester.view.physicalSize = const Size(1080, 1350);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.runAsync(() async {
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _FileAssetBundle('build/unit_test_assets'),
        child: MaterialApp(
          home: Scaffold(
            body: DhikrShareCard(
              dhikr: dhikr,
              categoryTitle: categoryTitle,
            ),
          ),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 600));
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await expectLater(find.byType(DhikrShareCard), matchesGoldenFile(name));
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadFonts();
    SharedPreferences.setMockInitialValues(<String, Object>{
      'tasbih.count': 214,
      'tasbih.target': 33,
      'tasbih.phrase': 0,
      'tasbih.phraseCount': 4,
    });
    await AppStorage.init();
    SettingsController.instance.load();
    TasbihState.load();
  });

  testWidgets('home light', (tester) async {
    await _render(
      tester,
      screen: Scaffold(
        body: HomeScreen(
          repository: AdhkarRepository(
            bundle: _FileAssetBundle('build/unit_test_assets'),
          ),
        ),
      ),
      brightness: Brightness.light,
      name: 'home_light',
    );
  });

  testWidgets('home dark', (tester) async {
    await _render(
      tester,
      screen: Scaffold(
        body: HomeScreen(
          repository: AdhkarRepository(
            bundle: _FileAssetBundle('build/unit_test_assets'),
          ),
        ),
      ),
      brightness: Brightness.dark,
      name: 'home_dark',
    );
  });

  testWidgets('tasbih light', (tester) async {
    await _render(
      tester,
      screen: const TasbihScreen(),
      brightness: Brightness.light,
      name: 'tasbih_light',
    );
  });

  testWidgets('tasbih dark', (tester) async {
    await _render(
      tester,
      screen: const TasbihScreen(),
      brightness: Brightness.dark,
      name: 'tasbih_dark',
    );
  });

  testWidgets('adhkar light', (tester) async {
    await _render(
      tester,
      screen: Scaffold(
        body: AdhkarScreen(
          repository: AdhkarRepository(
            bundle: _FileAssetBundle('build/unit_test_assets'),
          ),
        ),
      ),
      brightness: Brightness.light,
      name: 'adhkar_light',
    );
  });

  testWidgets('adhkar dark', (tester) async {
    await _render(
      tester,
      screen: Scaffold(
        body: AdhkarScreen(
          repository: AdhkarRepository(
            bundle: _FileAssetBundle('build/unit_test_assets'),
          ),
        ),
      ),
      brightness: Brightness.dark,
      name: 'adhkar_dark',
    );
  });

  testWidgets('adhkar light - Amiri Quran font', (tester) async {
    AppTheme.adhkarFont = 'AmiriQuran';
    addTearDown(() => AppTheme.adhkarFont = AppTheme.textFont);
    await _render(
      tester,
      screen: Scaffold(
        body: AdhkarScreen(
          repository: AdhkarRepository(
            bundle: _FileAssetBundle('build/unit_test_assets'),
          ),
        ),
      ),
      brightness: Brightness.light,
      name: 'adhkar_light_amiri_quran',
    );
  });

  testWidgets('share card', (tester) async {
    // أقصر ذكر له سطر مصدر — الطرف الأول من المدى، من الملف الحقيقي.
    final sample = await _cardSample(shortest: true);
    await _renderCard(tester, sample.$1, sample.$2, 'goldens/share_card.png');
  });

  testWidgets('share card - longest dhikr', (tester) async {
    // أطول ذكر في الملف الحقيقي — الطرف التاني من المدى.
    final sample = await _cardSample(shortest: false);
    await _renderCard(
      tester,
      sample.$1,
      sample.$2,
      'goldens/share_card_long.png',
    );
  });

  testWidgets('quran baqarah light', (tester) async {
    final repository = QuranRepository(
      bundle: _FileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repository.load());
    await _render(
      tester,
      screen: SurahReaderScreen(repository: repository, surahIndex: 2),
      brightness: Brightness.light,
      name: 'quran_baqarah_light',
    );
  });

  testWidgets('prayer light', (tester) async {
    await _render(
      tester,
      screen: const Scaffold(body: PrayerTimesScreen()),
      brightness: Brightness.light,
      name: 'prayer_light',
    );
  });

  testWidgets('prayer dark', (tester) async {
    await _render(
      tester,
      screen: const Scaffold(body: PrayerTimesScreen()),
      brightness: Brightness.dark,
      name: 'prayer_dark',
    );
  });
}
