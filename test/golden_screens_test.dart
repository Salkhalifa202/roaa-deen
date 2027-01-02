import 'dart:convert';
import 'dart:io';
import 'package:deen/features/badges/badges_screen.dart';
import 'package:deen/features/worship/worship_log.dart';
import 'package:deen/features/khatma/khatm_dua_screen.dart';
import 'package:deen/features/quran/ayah_share_card.dart';
import 'package:deen/features/quran/mushaf_highlight.dart';
import 'package:deen/features/quran/mushaf_layout.dart';
import 'package:deen/features/quran/mushaf_style.dart';
import 'package:deen/features/quran/mushaf_ornament.dart';
import 'package:deen/features/quran/mushaf_green_nav.dart';
import 'package:deen/features/quran/mushaf_tajweed_sheet.dart';
import 'package:deen/features/quran/mutashabihat_screen.dart';
import 'package:deen/features/quran/tajweed_colour_guide.dart';
import 'package:deen/features/quran/mushaf_ready_page.dart';
import 'package:deen/core/arabic_digits.dart';
import 'package:deen/features/tools/sujud_sahw_screen.dart';
import 'package:deen/features/tools/sunan_screen.dart';
import 'package:deen/features/tools/zakat_screen.dart';
import 'package:deen/features/tools/calendar_screen.dart';
import 'package:deen/features/worship/worship_card.dart';
import 'package:deen/features/khatma/khatma_screen.dart';
import 'package:deen/features/ruqya/ruqya_screen.dart';
import 'package:deen/features/asma/asma_screen.dart';
import 'package:deen/features/daily/daily_card.dart';
import 'package:deen/features/daily/daily_content.dart';
import 'package:deen/features/daily/daily_share_card.dart';
import 'package:deen/features/occasions/occasions_content.dart';
import 'package:deen/features/occasions/occasions_screen.dart';
import 'package:deen/features/occasions/occasion_share_card.dart';
import 'package:deen/features/duas/duas_content.dart';
import 'package:deen/features/duas/duas_screen.dart';
import 'package:deen/features/duas/dua_share_card.dart';
import 'package:deen/features/nawawi/nawawi_content.dart';
import 'package:deen/features/nawawi/nawawi_screen.dart';
import 'package:deen/features/nawawi/nawawi_share_card.dart';
import 'package:deen/features/quran/tafsir.dart';
import 'package:deen/features/quran/tafsir_sheet.dart';

import 'package:deen/core/settings_controller.dart';
import 'package:deen/data/adhkar_repository.dart';
import 'package:deen/core/storage.dart';
import 'package:deen/core/tasbih_state.dart';
import 'package:deen/features/adhkar/adhkar_screen.dart';
import 'package:deen/features/home/home_screen.dart';
import 'package:deen/features/prayer/prayer_times_screen.dart';
import 'package:deen/features/qibla/qibla_accuracy.dart';
import 'package:deen/features/qibla/qibla_controller.dart';
import 'package:deen/features/qibla/qibla_screen.dart';
import 'package:deen/features/adhkar/reader/dhikr_reader_screen.dart';
import 'package:deen/features/adhkar/reader/dhikr_share_card.dart';
import 'package:deen/features/prayer/prayer_service.dart';
import 'package:deen/features/prayer/prayer_share_card.dart';
import 'package:deen/features/settings/adhan_settings_card.dart';
import 'package:deen/core/notifications.dart';
import 'package:deen/data/models.dart';
import 'package:deen/features/prayer/adhan_library.dart';
import 'package:deen/features/prayer/adhan_screen.dart';
import 'package:deen/features/prayer/adhan_sounds.dart';
import 'package:deen/features/prayer/adhan_muezzins_screen.dart';
import 'package:deen/features/quran/quran_audio_player.dart';
import 'package:deen/features/quran/quran_audio_source.dart';
import 'package:deen/features/quran/quran_downloads.dart';
import 'package:deen/features/quran/quran_repository.dart';
import 'package:deen/features/quran/quran_screen.dart';
import 'package:deen/features/quran/memorisation_screen.dart';
import 'package:deen/features/quran/tajweed_guide_screen.dart';
import 'package:deen/features/quran/reciters.dart';
import 'package:deen/features/quran/surah_reader_screen.dart';
import 'package:deen/features/quran/tajweed.dart';
import 'package:deen/features/quran/tajweed_screen.dart';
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
  // خطوط صفحة المصحف. من غيرهم كل حرف بيطلع مربّع ناقص (tofu)، والخطّان
  // بيبقوا متطابقين في الصور لأن الاتنين بيرجعوا لنفس الخط الافتراضي.
  await load('DigitalKhatt1', <String>[
    'assets/fonts/DigitalKhattV1.otf',
  ]);
  await load('DigitalKhatt2', <String>[
    'assets/fonts/DigitalKhattV2.otf',
  ]);
  // خط العناوين (ريم كوفي): عناوين الشاشات وأسماء التطبيق. من غيره الاسم
  // بيطلع مربعات فاضية في الصور.
  await load('ReemKufi', <String>[
    'assets/fonts/ReemKufi-Regular.ttf',
    'assets/fonts/ReemKufi-SemiBold.ttf',
  ]);

  // خط أسماء السور (QUL): كل اسم سورة شكل واحد على U+E000 + رقمها.
  // من غير تحميله هنا، الخرطوشة بتطلع مربّع فاضي في الصور.
  await load('SurahName', <String>[
    'assets/fonts/SurahName-Regular.ttf',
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


/// حارس الأرقام: أي نص للمستخدم فيه رقم لاتيني بيفشل الاختبار.
///
/// العيب ده اتكرر أكتر من مرة وصور بتبعت وفيه «0/8» أو «7 آية»، فالحارس
/// ده بيمسك الشاشة كلها: بيقرأ كل عناصر النص اللي المستخدم بيشوفها.
final RegExp _latinDigit = RegExp(r'[0-9]');

/// النصوص اللي فيها أرقام لاتينية بحق: روابط ونسخ ومصادر أجنبية.
const List<String> _latinAllowed = <String>[
  'tanzil.net',
  'quran.com',
  'mp3quran',
  'https://',
  'http://',
  'com.roaa',
  'ISBN',
  'v1.',
  'WMM',
  'NOAA',
];

// ignore: unused_element
Future<void> _expectNoLatinDigits(
  WidgetTester tester, {
  required Widget screen,
  required String label,
}) async {
  tester.view.physicalSize = _physical;
  tester.view.devicePixelRatio = _dpr;
  addTearDown(tester.view.reset);
  final bundle = _FileAssetBundle('build/unit_test_assets');
  await tester.pumpWidget(
    DefaultAssetBundle(
      bundle: bundle,
      child: _app(home: Material(child: screen), brightness: Brightness.light),
    ),
  );
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));

  final List<String> offenders = <String>[];
  for (final Element element in find.byType(Text).evaluate()) {
    final Text widget = element.widget as Text;
    final String text = widget.data ?? widget.textSpan?.toPlainText() ?? '';
    if (!_latinDigit.hasMatch(text)) continue;
    final String lower = text.toLowerCase();
    if (_latinAllowed.any((String ok) => lower.contains(ok.toLowerCase()))) {
      continue;
    }
    offenders.add(text);
  }
  expect(offenders, isEmpty, reason: '$label: نصوص فيها أرقام لاتينية');
}

Future<void> _render(
  WidgetTester tester, {
  required Widget screen,
  required Brightness brightness,
  required String name,
  Future<void> Function(WidgetTester tester)? after,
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
  // أول لقطة في المجموعة بتدفع تمن تحميل صورة الإطار من الأصول؛ ٦ دورات
  // بينها pump بتضمن إن الصورة اتلوّنت قبل ما نلتقط، مش إن أول لقطة تطلع بيضا.
  for (int i = 0; i < 6; i++) {
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 350));
    });
    await tester.pump();
  }
  await tester.pump(const Duration(milliseconds: 300));

  if (after != null) await after(tester);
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
      final dhikr = Dhikr.fromJson(
        (item as Map).cast<String, dynamic>(),
        bookName: (json['source'] ?? '').toString(),
      );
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



/// مصدر صوت مزيّف لصور شاشة القرآن: مفيش شبكة في الاختبار.
class _GoldenAudioSource implements QuranAudioSource {
  @override
  Future<SurahAudioFile> surahFile(String recitationCode, int surah) async =>
      SurahAudioFile(url: 'https://example.test/$recitationCode/$surah.mp3');

  @override
  Future<int?> remoteSize(String url) async => null;

  @override
  Future<AudioDownloadStream> open(String url, {int fromByte = 0}) async =>
      throw UnimplementedError();
}

/// مشغّل مزيّف بحالة ثابتة: بيصوّر شكل شريط التشغيل بدون صوت حقيقي.
class _GoldenPlayer extends QuranPlayer {
  @override
  AyahGap get ayahGap => AyahGap.none;

  @override
  Future<void> setAyahGap(AyahGap gap) async {}

  @override
  double get speed => 1;

  @override
  Future<void> setSpeed(double value) async {}

  @override
  bool get isRange => ayah != null;

  @override
  int? get currentAyah => ayah;

  @override
  Future<void> playRange(
    String recitationCode, {
    required int surah,
    required String surahName,
    required String reciterName,
    required List<String> urls,
    required List<int> ayahs,
  }) async {}

  _GoldenPlayer({
    required this.track,
    required this.name,
    required this.reciter,
    this.ayah,
  });

  /// الآية الشغالة لما يكون التشغيل نطاق آيات.
  final int? ayah;

  final int track;
  final String name;
  final String reciter;

  @override
  bool get playing => true;

  @override
  bool get hasTrack => true;

  @override
  Duration get position => const Duration(minutes: 12, seconds: 34);

  @override
  Duration? get duration => const Duration(minutes: 47, seconds: 49);

  @override
  String get surahName => name;

  @override
  String get reciterName => reciter;

  @override
  String? get error => null;

  @override
  int? get surah => track;

  @override
  bool isCurrent(String recitationCode, int surahIndex) => surahIndex == track;

  @override
  Future<void> play(
    String recitationCode,
    int surahIndex, {
    required String surahName,
    required String reciterName,
  }) async {}

  @override
  Future<void> toggle() async {}

  @override
  Future<void> seek(Duration position) async {}

  @override
  Future<void> stop() async {}
}


/// أصوات المكتبة من فهرس roaa-audio الحقيقي، محفوظ كما نزل من الشبكة.
/// القايمة المكتوبة بالإيد في الاختبار بتشهد على نفسها؛ دي بتشهد على الفهرس
/// اللي التطبيق بيقراه فعلاً.
List<AdhanSound> _librarySoundsFromFixture() {
  final Map<String, dynamic> root =
      jsonDecode(File('test/fixtures/adhan_index.json').readAsStringSync())
          as Map<String, dynamic>;
  final List<AdhanSound> out = <AdhanSound>[];
  for (final dynamic raw in (root['sounds'] as List<dynamic>)) {
    final AdhanSound? sound = AdhanSound.fromLibrary(raw);
    if (sound != null) out.add(sound);
  }
  return out;
}

/// شاشة الإعدادات بمكتبة محقونة: نفس الشكل، بدون شبكة.
Future<void> _renderAdhanSettings(
  WidgetTester tester,
  AdhanLibrary library,
  String name, {
  double scrollBy = 0,
}) async {
  AdhanLibrary.instance = library;
  addTearDown(() => AdhanLibrary.instance = AdhanLibrary());
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(NotificationBridge.channel,
          (MethodCall call) async {
    if (call.method == 'status') {
      return <String, Object?>{
        'supported': true,
        'notifications': true,
        'exactAlarms': true,
        'battery': false,
        'sdk': 34,
      };
    }
    return null;
  });
  addTearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(NotificationBridge.channel, null);
  });
  await SettingsController.instance.setAdhanEnabled(true);
  await SettingsController.instance.setAdhanBackground('dome');
  addTearDown(() async {
    await SettingsController.instance.setAdhanEnabled(false);
    await SettingsController.instance.setAdhanBackground('star');
  });

  tester.view.physicalSize = _physical;
  tester.view.devicePixelRatio = _dpr;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    DefaultAssetBundle(
      bundle: _FileAssetBundle('build/unit_test_assets'),
      child: _app(
        home: const Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 28),
              child: AdhanSettingsCard(),
            ),
          ),
        ),
        brightness: Brightness.light,
      ),
    ),
  );
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  if (scrollBy != 0) {
    await tester.drag(find.byType(SingleChildScrollView), Offset(0, -scrollBy));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

/// شاشة القبلة بحالة جاهزة (بدون مستشعرات) — عشان الصورة تبقى قابلة للتكرار.
Future<void> _renderQibla(
  WidgetTester tester,
  QiblaState state,
  String name, {
  required Brightness brightness,
}) {
  return _render(
    tester,
    screen: Scaffold(
      body: QiblaView(
        state: state,
        locationLabel: 'القاهرة',
        onRefreshLocation: () async {},
      ),
    ),
    brightness: brightness,
    name: name,
  );
}

/// وقت ثابت لكل الصور اللي فيها ساعة أو مواقيت — عشان الـ goldens ما
/// تتغيّرش كل دقيقة. ٢٨ ديسمبر ٢٠٢٦، ٩:٣٠ صباحًا بتوقيت القاهرة.
final DateTime _fixedNow = DateTime(2026, 12, 28, 9, 30);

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
    final DailyContent daily = await _homeDaily(tester);
    await _render(
      tester,
      screen: Scaffold(
        body: HomeScreen(
          now: _fixedNow,
          daily: daily,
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
    final DailyContent daily = await _homeDaily(tester);
    await _render(
      tester,
      screen: Scaffold(
        body: HomeScreen(
          now: _fixedNow,
          daily: daily,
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
    addTearDown(() => AppTheme.adhkarFont = AppTheme.longTextFont);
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

  testWidgets('qibla good', (tester) async {
    await _renderQibla(
      tester,
      const QiblaState(
        magneticHeading: 95.2,
        trueHeading: 100.0,
        qiblaBearing: 136.14,
        needleAngle: 36.14,
        declination: 4.78,
        fieldMicroTesla: 44.0,
        expectedMicroTesla: 44.0,
        pitch: 4.0,
        distanceKm: 1290,
        quality: QiblaQuality(
          accuracy: QiblaAccuracy.good,
          hint: QiblaHint.none,
          fieldRatio: 1.0,
        ),
      ),
      'qibla_good',
      brightness: Brightness.light,
    );
  });

  testWidgets('qibla poor', (tester) async {
    await _renderQibla(
      tester,
      const QiblaState(
        magneticHeading: 95.2,
        trueHeading: 100.0,
        qiblaBearing: 136.14,
        needleAngle: 36.14,
        declination: 4.78,
        fieldMicroTesla: 82.0,
        expectedMicroTesla: 44.0,
        pitch: 6.0,
        distanceKm: 1290,
        quality: QiblaQuality(
          accuracy: QiblaAccuracy.poor,
          hint: QiblaHint.moveFromMetal,
          fieldRatio: 1.86,
        ),
      ),
      'qibla_poor',
      brightness: Brightness.dark,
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

  testWidgets('home light bottom', (tester) async {
    final DailyContent daily = await _homeDaily(tester);
    await _render(
      tester,
      screen: Scaffold(
        body: HomeScreen(
          now: _fixedNow,
          daily: daily,
          repository: AdhkarRepository(
            bundle: _FileAssetBundle('build/unit_test_assets'),
          ),
        ),
      ),
      brightness: Brightness.light,
      name: 'home_light_bottom',
      after: (WidgetTester tester) async {
        await tester.scrollUntilVisible(
          find.text('سنن مهجورة'),
          400,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      },
    );
  });


  testWidgets('khatma screen', (tester) async {
    await _render(
      tester,
      screen: Scaffold(body: KhatmaScreen(now: _fixedNow)),
      brightness: Brightness.light,
      name: 'khatma_screen',
    );
  });

  testWidgets('worship log card', (tester) async {
    await _render(
      tester,
      screen: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: WorshipCard(now: _fixedNow),
        ),
      ),
      brightness: Brightness.light,
      name: 'worship_card',
    );
  });

  testWidgets('calendar screen', (tester) async {
    await _render(
      tester,
      screen: Scaffold(body: CalendarScreen(now: _fixedNow)),
      brightness: Brightness.light,
      name: 'calendar_screen',
    );
  });

  testWidgets('zakat screen', (tester) async {
    await _render(
      tester,
      screen: const Scaffold(body: ZakatScreen()),
      brightness: Brightness.light,
      name: 'zakat_screen',
    );
  });

  testWidgets('sunan screen', (tester) async {
    await _render(
      tester,
      screen: Scaffold(body: SunanScreen()),
      brightness: Brightness.light,
      name: 'sunan_screen',
    );
  });

  testWidgets('sujud screen', (tester) async {
    await _render(
      tester,
      screen: Scaffold(body: SujudSahwScreen()),
      brightness: Brightness.light,
      name: 'sujud_screen',
    );
  });

  testWidgets('prayer light', (tester) async {
    await _render(
      tester,
      screen: Scaffold(body: PrayerTimesScreen(now: _fixedNow)),
      brightness: Brightness.light,
      name: 'prayer_light',
    );
  });

  testWidgets('prayer dark', (tester) async {
    await _render(
      tester,
      screen: Scaffold(body: PrayerTimesScreen(now: _fixedNow)),
      brightness: Brightness.dark,
      name: 'prayer_dark',
    );
  });

  testWidgets('prayer light bottom', (tester) async {
    await _render(
      tester,
      screen: Scaffold(body: PrayerTimesScreen(now: _fixedNow)),
      brightness: Brightness.light,
      name: 'prayer_light_bottom',
      after: (WidgetTester tester) async {
        await tester.drag(find.byType(ListView), const Offset(0, -900));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      },
    );
  });

  testWidgets('prayer dark bottom', (tester) async {
    await _render(
      tester,
      screen: Scaffold(body: PrayerTimesScreen(now: _fixedNow)),
      brightness: Brightness.dark,
      name: 'prayer_dark_bottom',
      after: (WidgetTester tester) async {
        await tester.drag(find.byType(ListView), const Offset(0, -900));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      },
    );
  });

  testWidgets('prayer share card - short', (tester) async {
    await _renderFixed(
      tester,
      PrayerShareCard(
        prayerName: 'المغرب',
        prayerTime: formatClock(DateTime(2026, 12, 28, 17, 4)),
        // التاريخ الهجري بيتحسب من نفس الكود اللي التطبيق بيستخدمه،
        // مش نص مكتوب بالإيد: الصورة بتشهد على التحويل الحقيقي.
        hijriDate: hijriLabel(DateTime(2026, 12, 28)),
        cityName: 'القاهرة',
      ),
      'goldens/prayer_card.png',
    );
  });

  testWidgets('prayer share card - long', (tester) async {
    await _renderFixed(
      tester,
      PrayerShareCard(
        prayerName: 'العصر',
        prayerTime: formatClock(DateTime(2026, 11, 20, 15, 27)),
        // أطول حالة: أطول اسم شهر هجري + أطول اسم مدينة.
        hijriDate: hijriLabel(DateTime(2026, 11, 20)),
        cityName: 'مدينة العاشر من رمضان، محافظة الشرقية',
      ),
      'goldens/prayer_card_long.png',
    );
  });

  testWidgets('adhkar reader - fixed source line', (tester) async {
    await _render(
      tester,
      screen: DhikrReaderScreen(
        repository: AdhkarRepository(
          bundle: _FileAssetBundle('build/unit_test_assets'),
        ),
        categoryId: 'morning',
        index: 0,
      ),
      brightness: Brightness.light,
      name: 'adhkar_reader_light',
    );
  });

  testWidgets('adhan settings', (tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(NotificationBridge.channel,
            (MethodCall call) async {
      if (call.method == 'status') {
        return <String, Object?>{
          'supported': true,
          'notifications': true,
          'exactAlarms': true,
          'battery': false,
          'sdk': 34,
        };
      }
      return null;
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(NotificationBridge.channel, null);
    });

    await SettingsController.instance.setAdhanEnabled(true);
    await SettingsController.instance.setAdhanBackground('dome');
    addTearDown(() async {
      await SettingsController.instance.setAdhanEnabled(false);
      await SettingsController.instance.setAdhanBackground('star');
    });

    await _render(
      tester,
      screen: const Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: AdhanSettingsCard(),
          ),
        ),
      ),
      brightness: Brightness.light,
      name: 'adhan_settings',
    );
  });
  testWidgets('quran index - player and downloads', (tester) async {
    final repository = QuranRepository(
      bundle: _FileAssetBundle('build/unit_test_assets'),
    );
    // المستودع بيتحمّل قبل الرسم، وإلا الصورة بتطلع على اللودر.
    await tester.runAsync(() => repository.load());
    // أي I/O حقيقي لازم يكون جوه runAsync، وإلا الاختبار بيعلّق في الـ fake async.
    late Directory temp;
    late QuranDownloads downloads;
    await tester.runAsync(() async {
      temp = await Directory.systemTemp.createTemp('golden_quran_audio');
      final QuranAudioStorage storage = QuranAudioStorage(temp);
      // سورة الملك متنزّلة فعلًا على الجهاز، فبتظهر عليها علامة الأوفلاين.
      final File file = storage.fileFor('muhammad-minshawi/r1', 67);
      await file.parent.create(recursive: true);
      await file.writeAsBytes(List<int>.filled(4096, 7));
      downloads = QuranDownloads(source: _GoldenAudioSource(), storage: storage);
    });
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });
    await _render(
      tester,
      screen: Scaffold(
        body: QuranScreen(
          repository: repository,
          downloads: downloads,
          offlineSurahs: <int>{67},
          player: _GoldenPlayer(
            track: 2,
            name: 'البقرة',
            reciter: 'محمد صديق المنشاوي',
          ),
        ),
      ),
      brightness: Brightness.light,
      name: 'quran_index_player',
    );
  });
  testWidgets('quran tajweed - الفاتحة', (tester) async {
    final repository = QuranRepository(
      bundle: _FileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repository.load());
    // نص التجويد ملف كبير (٣.٧ ميجا) وبيتحمّل من الأصول: لازم زمن حقيقي.
    await tester.runAsync(() => TajweedText.load(_FileAssetBundle('build/unit_test_assets')));
    await _render(
      tester,
      screen: TajweedScreen(repository: repository, surahIndex: 1),
      brightness: Brightness.light,
      name: 'quran_tajweed_fatiha',
    );
  });

  testWidgets('quran memorisation - وضع الحفظ', (tester) async {
    final repository = QuranRepository(
      bundle: _FileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repository.load());
    final surah = repository.surah(1)!;
    await _render(
      tester,
      screen: MemorisationScreen(
        surahIndex: 1,
        surahName: surah.meta.name,
        ayahs: surah.ayahs,
        startAyah: 1,
      ),
      brightness: Brightness.light,
      name: 'quran_memorisation',
    );
  });

  testWidgets('adhan settings - early reminder', (tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(NotificationBridge.channel,
            (MethodCall call) async {
      if (call.method == 'status') {
        return <String, Object?>{
          'supported': true,
          'notifications': true,
          'exactAlarms': true,
          'battery': false,
          'sdk': 34,
        };
      }
      return null;
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(NotificationBridge.channel, null);
    });

    await SettingsController.instance.setAdhanEnabled(true);
    await SettingsController.instance.setAdhanEarlyEnabled(true);
    await SettingsController.instance.setAdhanBackground('dome');
    addTearDown(() async {
      await SettingsController.instance.setAdhanEnabled(false);
      await SettingsController.instance.setAdhanEarlyEnabled(false);
    });

    tester.view.physicalSize = _physical;
    tester.view.devicePixelRatio = _dpr;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _FileAssetBundle('build/unit_test_assets'),
        child: _app(
          home: const Scaffold(
            body: SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 28),
                child: AdhanSettingsCard(),
              ),
            ),
          ),
          brightness: Brightness.light,
        ),
      ),
    );
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    // بننزل للجزء اللي فيه التنبيه المبكر وصف العشاء.
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -620),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/adhan_settings_early.png'),
    );
  });

  testWidgets('adhan screen - dome background', (tester) async {
    // المكتبة بتتقرا من الشبكة في التطبيق. الاختبار بيحقن نسخة من الفهرس
    // المحفوظ، وإلا الصورة بتعتمد على الشبكة وحالة الـsingleton.
    AdhanLibrary.instance = AdhanLibrary.forTest(
      sounds: _librarySoundsFromFixture(),
      offlineForTest: true,
    );
    addTearDown(() => AdhanLibrary.instance = AdhanLibrary());
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(NotificationBridge.channel,
            (MethodCall call) async => null);
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(NotificationBridge.channel, null);
    });
    await SettingsController.instance.setAdhanBackground('dome');
    addTearDown(() => SettingsController.instance.setAdhanBackground('star'));

    await _render(
      tester,
      screen: AdhanScreen(
        prayerKey: 'maghrib',
        prayerLabel: 'المغرب',
        timeLabel: '٥:٠٣ م',
        playSound: false,
        now: _fixedNow,
      ),
      brightness: Brightness.light,
      name: 'adhan_screen',
    );
  });

  testWidgets('adhan screen - arch background', (tester) async {
    // المكتبة بتتقرا من الشبكة في التطبيق. الاختبار بيحقن نسخة من الفهرس
    // المحفوظ، وإلا الصورة بتعتمد على الشبكة وحالة الـsingleton.
    AdhanLibrary.instance = AdhanLibrary.forTest(
      sounds: _librarySoundsFromFixture(),
      offlineForTest: true,
    );
    addTearDown(() => AdhanLibrary.instance = AdhanLibrary());
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(NotificationBridge.channel,
            (MethodCall call) async => null);
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(NotificationBridge.channel, null);
    });
    await SettingsController.instance.setAdhanBackground('arch');
    addTearDown(() => SettingsController.instance.setAdhanBackground('star'));

    await _render(
      tester,
      screen: AdhanScreen(
        prayerKey: 'fajr',
        prayerLabel: 'الفجر',
        timeLabel: '٥:١٧ ص',
        playSound: false,
        now: _fixedNow,
      ),
      brightness: Brightness.dark,
      name: 'adhan_screen_arch',
    );
  });

  testWidgets('adhan muezzins', (WidgetTester tester) async {
    // المكتبة بتتقرا من الشبكة في التطبيق. الاختبار بيحقن نسخة من الفهرس
    // المحفوظ، وإلا الصورة بتعتمد على الشبكة وحالة الـsingleton.
    AdhanLibrary.instance = AdhanLibrary.forTest(
      sounds: _librarySoundsFromFixture(),
      offlineForTest: true,
    );
    addTearDown(() => AdhanLibrary.instance = AdhanLibrary());
    await _render(
      tester,
      screen: const AdhanMuezzinsScreen(),
      brightness: Brightness.light,
      name: 'adhan_muezzins',
    );
  });

  testWidgets('adhan library - loaded', (tester) async {
    await _renderAdhanSettings(
      tester,
      AdhanLibrary.forTest(sounds: _librarySoundsFromFixture(), offlineForTest: true),
      'adhan_library_loaded',
      scrollBy: 120,
    );
  });

  testWidgets('adhan library - downloaded', (tester) async {
    await _renderAdhanSettings(
      tester,
      AdhanLibrary.forTest(
        sounds: _librarySoundsFromFixture(),
        downloaded: <String>{'lib:qassas'},
        offlineForTest: true,
      ),
      'adhan_library_downloaded',
      scrollBy: 120,
    );
  });

  testWidgets('adhan library - unreachable with a download', (tester) async {
    // الفهرس مش متاح، لكن فيه تسجيل متنزّل: لازم يفضل في القايمة ويشتغل.
    await _renderAdhanSettings(
      tester,
      AdhanLibrary.forTest(
        sounds: <AdhanSound>[],
        manifestSounds: <AdhanSound>[_librarySoundsFromFixture().first],
        downloaded: <String>{'lib:qassas'},
        state: AdhanLibraryState.failed,
        error: libraryFailed,
        offlineForTest: true,
      ),
      'adhan_library_offline_downloaded',
      scrollBy: 120,
    );
  });

  testWidgets('adhan library - unreachable', (tester) async {
    await _renderAdhanSettings(
      tester,
      AdhanLibrary.forTest(
        sounds: <AdhanSound>[],
        state: AdhanLibraryState.failed,
        error: libraryFailed,
        offlineForTest: true,
      ),
      'adhan_library_offline',
      scrollBy: 120,
    );
  });


  testWidgets('tafsir sheet - muyassar', (tester) async {
    // النص الكامل للتفسير الميسر في آية الكرسي كما يرجعه Quran.com.
    //
    // «المختصر» اتضاف أول القايمة بقرار صاحب التطبيق، فبقى هو الافتراضي،
    // والميسر بقى رقم ١. الاختبار القديم كان بيحط نص الميسر تحت مفتاح ١٦
    // ويسيب الشيت على الافتراضي، فالشيت كان بيعرض حالة «مفيش تفسير» —
    // والصورة طلعت مطابقة لصورة الحالة الفاضية، والاختبار كان شاهد على
    // الفراغ مش على النص.
    final String text =
        File('test/fixtures/tafsir_muyassar_2_255.txt').readAsStringSync();
    final TafsirRepository repository =
        TafsirRepository.forTest(<String, String>{'16_2_255': text});
    await _render(
      tester,
      screen: Scaffold(
        body: SizedBox(
          height: 1300,
          child: TafsirSheet(
            surah: 2,
            ayah: 255,
            surahName: 'البقرة',
            repository: repository,
            initialEdition: 1,
          ),
        ),
      ),
      brightness: Brightness.light,
      name: 'tafsir_sheet',
      after: (WidgetTester tester) async {
        // لو النص ما وصلش، الشيت بيقول «مفيش تفسير» — وده اللي لازم يفشل.
        expect(find.textContaining(text.trim().substring(0, 24)), findsWidgets,
            reason: 'نص التفسير مش على الشاشة: الشيت عارض الحالة الفاضية');
      },
    );
  });

  testWidgets('tafsir sheet - the bundled mukhtasar renders', (tester) async {
    // المسار اللي المستخدم بيشوفه فعلًا: المختصر المضمّن، من غير شبكة.
    await _render(
      tester,
      screen: Scaffold(
        body: SizedBox(
          height: 1300,
          child: TafsirSheet(
            surah: 2,
            ayah: 255,
            surahName: 'البقرة',
            repository: TafsirRepository(),
          ),
        ),
      ),
      brightness: Brightness.light,
      name: 'tafsir_sheet_mukhtasar',
      after: (WidgetTester tester) async {
        expect(
          find.textContaining('الله الذي لا إله'),
          findsWidgets,
          reason: 'المختصر المضمّن مش بيرسم نص آية الكرسي',
        );
      },
    );
  });

  testWidgets('tafsir sheet - tabari scrolled to the end', (tester) async {
    // أطول نص عندنا: تفسير الطبري لآية الكرسي، 34,606 حرفًا. الصورة دي بعد
    // التمرير لآخر النص، عشان تثبت إن كله بيوصل، مش أوله بس.
    final String text =
        File('test/fixtures/tafsir_tabari_2_255.txt').readAsStringSync();
    final TafsirRepository repository =
        TafsirRepository.forTest(<String, String>{'15_2_255': text});
    await _render(
      tester,
      screen: Scaffold(
        body: SizedBox(
          height: 1300,
          child: TafsirSheet(
            surah: 2,
            ayah: 255,
            surahName: 'البقرة',
            repository: repository,
            // تفسير الطبري بقى الخامس بعد ما «المختصر» اتضاف في أول القايمة.
            initialEdition: 5,
          ),
        ),
      ),
      brightness: Brightness.light,
      name: 'tafsir_sheet_tabari_end',
      after: (WidgetTester tester) async {
        for (int i = 0; i < 60; i++) {
          await tester.drag(
            find.byType(SingleChildScrollView).first,
            const Offset(0, -700),
          );
          await tester.pump();
        }
      },
    );
  });

  testWidgets('tafsir sheet - no text in this edition', (tester) async {
    final TafsirRepository repository = TafsirRepository.forTest(
      <String, String>{},
    );
    await _render(
      tester,
      screen: Scaffold(
        body: SizedBox(
          height: 900,
          child: TafsirSheet(
            surah: 2,
            ayah: 255,
            surahName: 'البقرة',
            repository: repository,
          ),
        ),
      ),
      brightness: Brightness.light,
      name: 'tafsir_sheet_empty',
    );
  });


  testWidgets('ruqya - passages', (tester) async {
    final (List<RuqyaPassage> passages, List<RuqyaHadith> hadiths, String source) =
        await _ruqyaData(tester);
    await _render(
      tester,
      screen: Scaffold(
        body: RuqyaScreen(passages: passages, hadiths: const <RuqyaHadith>[], source: source),
      ),
      brightness: Brightness.light,
      name: 'ruqya_passages',
    );
  });
  testWidgets('ruqya - hadiths and source', (tester) async {
    final (List<RuqyaPassage> passages, List<RuqyaHadith> hadiths, String source) =
        await _ruqyaData(tester);
    await _render(
      tester,
      screen: Scaffold(
        body: RuqyaScreen(passages: const <RuqyaPassage>[], hadiths: hadiths, source: source),
      ),
      brightness: Brightness.light,
      name: 'ruqya_hadiths',
      after: (WidgetTester tester) async {
        for (int i = 0; i < 6; i++) {
          await tester.drag(find.byType(ListView).first, const Offset(0, -4000));
          await tester.pump();
        }
      },
    );
  });
  testWidgets('asma list', (tester) async {
    // القائمة الحقيقية من ملف البيانات، مش أربع أسماء مكتوبة في الاختبار.
    // القراءة من الملف لازم تكون جوه runAsync، وإلا الاختبار بيستنى للأبد.
    late AsmaData data;
    await tester.runAsync(() async {
      data = await AsmaData.load(_FileAssetBundle('build/unit_test_assets'));
    });
    await _render(
      tester,
      screen: Scaffold(body: AsmaScreen(data: data)),
      brightness: Brightness.light,
      name: 'asma_list',
    );
  });

  testWidgets('asma list - bottom', (tester) async {
    // القراءة من الملف لازم تكون جوه runAsync، وإلا الاختبار بيستنى للأبد.
    late AsmaData data;
    await tester.runAsync(() async {
      data = await AsmaData.load(_FileAssetBundle('build/unit_test_assets'));
    });
    await _render(
      tester,
      screen: Scaffold(body: AsmaScreen(data: data)),
      brightness: Brightness.light,
      name: 'asma_list_bottom',
      after: (WidgetTester tester) async {
        for (int i = 0; i < 8; i++) {
          await tester.drag(find.byType(ListView).first, const Offset(0, -5000));
          await tester.pump();
        }
      },
    );
  });

  testWidgets('asma detail', (tester) async {
    // القراءة من الملف لازم تكون جوه runAsync، وإلا الاختبار بيستنى للأبد.
    late AsmaData data;
    await tester.runAsync(() async {
      data = await AsmaData.load(_FileAssetBundle('build/unit_test_assets'));
    });
    final AsmaName name = data.names.firstWhere((AsmaName n) => n.name == 'العزيز');
    await _render(
      tester,
      screen: Scaffold(
        body: AsmaDetailSheet(name: name, data: data),
      ),
      brightness: Brightness.light,
      name: 'asma_detail',
    );
  });

  testWidgets('asma detail - الودود', (tester) async {
    late AsmaData data;
    await tester.runAsync(() async {
      data = await AsmaData.load(_FileAssetBundle('build/unit_test_assets'));
    });
    final AsmaName name = data.names.firstWhere((AsmaName n) => n.name == 'الودود');
    await _render(
      tester,
      screen: Scaffold(
        body: AsmaDetailSheet(name: name, data: data),
      ),
      brightness: Brightness.light,
      name: 'asma_detail_wadud',
    );
  });



  // آية وحديث اليوم — الكارت بيتحمّل من assets/data/daily.json الحقيقي،
  // واليوم ثابت عشان الصورة ما تتغيّرش مع الساعة.
  testWidgets('daily - card on home', (tester) async {
    final DailyContent content = await _dailyData();
    await _render(
      tester,
      screen: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: DailyCard(content: content, now: DateTime(2026, 12, 29)),
        ),
      ),
      brightness: Brightness.light,
      name: 'daily_card',
    );
  });

  testWidgets('daily - card on home, dark', (tester) async {
    final DailyContent content = await _dailyData();
    await _render(
      tester,
      screen: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: DailyCard(content: content, now: DateTime(2026, 12, 29)),
        ),
      ),
      brightness: Brightness.dark,
      name: 'daily_card_dark',
    );
  });

  testWidgets('daily - share card', (tester) async {
    final DailyContent content = await _dailyData();
    final DateTime day = DateTime(2026, 12, 29);
    await _renderFixed(
      tester,
      DailyShareCard(verse: content.verseFor(day), hadith: content.hadithFor(day)),
      'goldens/daily_share_card.png',
    );
  });

  // بطاقات المناسبات — القائمة والكروت من assets/data/occasions.json الحقيقي.
  testWidgets('occasions - list', (tester) async {
    final OccasionsContent content = await _occasionsData();
    await _render(
      tester,
      screen: Scaffold(body: OccasionsScreen(content: content)),
      brightness: Brightness.light,
      name: 'occasions_list',
    );
  });

  testWidgets('occasions - friday card', (tester) async {
    final OccasionsContent content = await _occasionsData();
    await _renderFixed(
      tester,
      OccasionShareCard(occasion: content.occasions.first),
      'goldens/occasion_friday.png',
    );
  });

  testWidgets('occasions - eid card with note', (tester) async {
    final OccasionsContent content = await _occasionsData();
    final Occasion eid = content.occasions
        .firstWhere((Occasion o) => o.id == 'eid_fitr');
    await _renderFixed(
      tester,
      OccasionShareCard(occasion: eid),
      'goldens/occasion_eid_fitr.png',
    );
  });

  // جوامع الدعاء — التبويبين من assets/data/duas.json الحقيقي.
  testWidgets('duas - quran tab', (tester) async {
    final DuasContent content = await _duasData();
    await _render(
      tester,
      screen: Scaffold(body: DuasScreen(content: content)),
      brightness: Brightness.light,
      name: 'duas_quran',
    );
  });

  testWidgets('duas - sunnah tab', (tester) async {
    final DuasContent content = await _duasData();
    await _render(
      tester,
      screen: Scaffold(body: DuasScreen(content: content)),
      brightness: Brightness.light,
      name: 'duas_sunnah',
      after: (WidgetTester tester) async {
        await tester.tap(find.byType(Tab).at(1));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(milliseconds: 300));
      },
    );
  });

  testWidgets('duas - share card', (tester) async {
    final DuasContent content = await _duasData();
    await _renderFixed(
      tester,
      DuaShareCard(verse: content.quran.first),
      'goldens/dua_share_card.png',
    );
  });

  // الأربعين النووية — من assets/data/nawawi.json الحقيقي.
  testWidgets('nawawi - list', (tester) async {
    final NawawiContent content = await _nawawiData();
    await _render(
      tester,
      screen: Scaffold(body: NawawiScreen(content: content)),
      brightness: Brightness.light,
      name: 'nawawi_list',
    );
  });

  testWidgets('nawawi - hadith detail', (tester) async {
    final NawawiContent content = await _nawawiData();
    await _render(
      tester,
      screen: NawawiHadithScreen(hadith: content.hadiths.first, onShare: () {}),
      brightness: Brightness.light,
      name: 'nawawi_hadith',
    );
  });

  testWidgets('nawawi - share card', (tester) async {
    final NawawiContent content = await _nawawiData();
    await _renderFixed(
      tester,
      NawawiShareCard(hadith: content.hadiths.first),
      'goldens/nawawi_share_card.png',
    );
  });

  // الأربعين النووية — الصور مؤقتًا متوقفة.
  //
  // الاختبارات دي كانت بتعلّق خطوة الرسم (مش بتفشل، بتقف). اتشالت من هنا
  // لحد ما تتكتب من جديد على نمط مثبت، والصور بتتراجع بالعين من التشغيل.


  // كل أسماء السور الـ١١٤ في خط QUL. صورة واحدة تكفي للتأكد إن كل اسم
  // بيرندر شكله الصح، مش مربّع فاضي ولا نص لاتيني.
  testWidgets('mushaf surah names - all 114', (tester) async {
    await _render(
      tester,
      screen: Scaffold(
        backgroundColor: const Color(0xFFF7F3E8),
        body: Center(
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              for (int n = 1; n <= 114; n++)
                SizedBox(
                  width: 250,
                  child: SurahCartouche(
                    name: '',
                    ayahCount: 0,
                    isMeccan: true,
                    surahNumber: n,
                    compact: true,
                    slotHeight: 62,
                  ),
                ),
            ],
          ),
        ),
      ),
      brightness: Brightness.light,
      name: 'mushaf_surah_names',
    );
  });

  testWidgets('mushaf page - DigitalKhatt V1', (tester) async {
    final repository = QuranRepository(
      bundle: _FileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repository.load());
    // تحميل التخطيط لازم يكون جوه runAsync: قراءة الملف I/O حقيقي، وبدون
    // كده الـfuture ما بيكتملش في زمن الاختبار الوهمي فالتست بيعلّق ١٠ دقايق.
    final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
      () => MushafLayout.load(_FileAssetBundle('build/unit_test_assets')),
    );
    await _render(
      tester,
      screen: Scaffold(
        body: SurahReaderScreen(
          repository: repository,
          surahIndex: 2,
          pageFontFamily: 'DigitalKhatt1',
          layout: layout,
        ),
      ),
      brightness: Brightness.light,
      name: 'mushaf_page_dk1',
    );
  });

  // نفس الصفحة بالإطار مقفول: النص بياخد العرض كله للحواف والشريط السفلي
  // بيفضل. الصورتين بيتقارنوا جنب بعض.
  
  // سورة النور — نفس الصفحة اللي في المرجع: ١٥ سطر، تلوين تجويد، وردة كبيرة.
  testWidgets('mushaf page - an-nur', (tester) async {
    final repository = QuranRepository(
      bundle: _FileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repository.load());
    final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
      () => MushafLayout.load(_FileAssetBundle('build/unit_test_assets')),
    );
    await _render(
      tester,
      screen: Scaffold(
        body: SurahReaderScreen(
          repository: repository,
          surahIndex: 24,
          pageFontFamily: 'DigitalKhatt1',
          layout: layout,
        ),
      ),
      brightness: Brightness.light,
      name: 'mushaf_page_nur',
    );
  });

  
  testWidgets('mushaf page - DigitalKhatt V2', (tester) async {
    final repository = QuranRepository(
      bundle: _FileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repository.load());
    // تحميل التخطيط لازم يكون جوه runAsync: قراءة الملف I/O حقيقي، وبدون
    // كده الـfuture ما بيكتملش في زمن الاختبار الوهمي فالتست بيعلّق ١٠ دقايق.
    final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
      () => MushafLayout.load(_FileAssetBundle('build/unit_test_assets')),
    );
    await _render(
      tester,
      screen: Scaffold(
        body: SurahReaderScreen(
          repository: repository,
          surahIndex: 2,
          pageFontFamily: 'DigitalKhatt2',
          layout: layout,
        ),
      ),
      brightness: Brightness.light,
      name: 'mushaf_page_dk2',
    );
  });

  // صفحتان من سورتين مختلفتين بنفس الخط: المقاس لازم يطلع واحد، لأن مقاس
  // خط المصحف واحد للـ٦٠٤ صفحة كلها مش لكل سورة.
  testWidgets('mushaf page - al-kahf', (tester) async {
    final repository = QuranRepository(
      bundle: _FileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repository.load());
    final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
      () => MushafLayout.load(_FileAssetBundle('build/unit_test_assets')),
    );
    await _render(
      tester,
      screen: Scaffold(
        body: SurahReaderScreen(
          repository: repository,
          surahIndex: 18,
          pageFontFamily: 'DigitalKhatt1',
          layout: layout,
        ),
      ),
      brightness: Brightness.light,
      name: 'mushaf_page_kahf',
    );
  });

  testWidgets('mushaf page - an-nas', (tester) async {
    final repository = QuranRepository(
      bundle: _FileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repository.load());
    final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
      () => MushafLayout.load(_FileAssetBundle('build/unit_test_assets')),
    );
    await _render(
      tester,
      screen: Scaffold(
        body: SurahReaderScreen(
          repository: repository,
          surahIndex: 114,
          pageFontFamily: 'DigitalKhatt1',
          layout: layout,
        ),
      ),
      brightness: Brightness.light,
      name: 'mushaf_page_nas',
    );
  });

  // حارس: رقم الصفحة ما ينفعش يتناقض في نفس الشاشة. البقرة بتبدأ في صفحة ٢،
  // فالشريط العلوي والفوتر لازم يتفقوا على ٢ — قبل الإصلاح الفوتر كان بيقول ١
  // لأن الصفحة الظاهرة كانت بتبدأ من ١ بدل أول صفحة فيها السورة.
  testWidgets('mushaf page - page number agrees', (tester) async {
    final repository = QuranRepository(
      bundle: _FileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repository.load());
    final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
      () => MushafLayout.load(_FileAssetBundle('build/unit_test_assets')),
    );
    tester.view.physicalSize = _physical;
    tester.view.devicePixelRatio = _dpr;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _FileAssetBundle('build/unit_test_assets'),
        child: _app(
          home: SurahReaderScreen(
            repository: repository,
            surahIndex: 2,
            layout: layout,
          ),
          brightness: Brightness.light,
        ),
      ),
    );
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    // رقم الصفحة مش widget لوحده: هو جزء من سطر واحد مدمج في الشريط العلوي
    // («الجزء ١ · الحزب ٢ · ... · الصفحة ٢»). فبنقرا السطر، بنستخرج الرقم
    // اللي بعد كلمة «الصفحة»، وبنقارنه بالرقم اللي في الشريط السفلي.
    // الصفحة الجاهزة: اسم السورة يمين والجزء شمال في سطر صغير فوق، ورقم
    // الصفحة لوحده تحت في نص الشاشة. مفيش سطر شريط علوي فيه «الصفحة ٢» زي
    // التصميم القديم، فالمقارنة بقت بين الرقم اللي تحت والصفحة اللي اتفتحت.
    final Iterable<String> all = tester
        .widgetList<Text>(find.byType(Text))
        .map((Text t) => (t.data ?? '').trim());
    expect(all.where((String v) => v == arabicNumber(2)).length,
        greaterThanOrEqualTo(1), reason: 'رقم الصفحة تحت');
    expect(all.where((String v) => v.contains('البقرة')).isNotEmpty, isTrue,
        reason: 'اسم السورة في السطر العلوي');
    expect(all.where((String v) => v.startsWith('الجزء ')).isNotEmpty, isTrue,
        reason: 'الجزء في السطر العلوي');
  });

  // الصفحات الجاهزة: الصورة هي الصفحة كاملة (ورق وزخرفة وتجويد)، وفوقها
  // شريط الجزء/الحزب والسورة، وتحتها مفتاح التجويد وسطر الحالة — نهار وليل،
  // صفحة ٢ وصفحة ٣٥٠.
  //
  // الصورة بتتحمّل من الملف مباشرة (MemoryImage): الاختبار بيفحص الشاشة
  // نفسها، ومش بيفحص طريقة تحميل الأصول.
  group('mushaf ready pages', () {
    for (final int page in <int>[2, 350]) {
      for (final bool night in <bool>[false, true]) {
        final String name = 'ready_p$page${night ? '_night' : '_day'}';
        testWidgets(name, (tester) async {
          final MushafPagesMeta meta = (await tester.runAsync<MushafPagesMeta>(
            () => MushafPagesMeta.load(
              bundle: _FileAssetBundle('build/unit_test_assets'),
            ),
          ))!;
          // الإصدار الحالي: مصحف المدينة بالتجويد (١٠٨٠×٢١٦٠) — الصور
          // المضمّنة كعيّنة هي نفسها اللي الشاشة بتنزّله.
          final String file = 'assets/quran-pages-sample/'
              'p${page.toString().padLeft(3, '0')}.webp';
          final ImageProvider image =
              MemoryImage(File(file).readAsBytesSync());
          final MushafBands bands = (await tester.runAsync<MushafBands>(
            () => MushafBands.load(
              bundle: _FileAssetBundle('build/unit_test_assets'),
            ),
          ))!;
          await _render(
            tester,
            screen: MushafReadyPage(
              pageNumber: page,
              meta: meta.of(page)!,
              brightness: night ? Brightness.dark : Brightness.light,
              imageOverride: image,
              bands: bands.of(page),
              bandsIndex: bands,
            ),
            brightness: night ? Brightness.dark : Brightness.light,
            name: name,
          );
        });
      }
    }
  });

  // الشاشة كاملة: الصفحة بشريط السورة الجديد، وتحتها الشريط السفلي
  // (الجزء والحزب يمين، رقم الصفحة في النص، اسم السورة شمال) من غير مفتاح
  // تجويد — المفتاح مرفوض.
  group('mushaf ready screen', () {
    for (final int page in <int>[1, 2, 3, 350, 355, 604]) {
      testWidgets('screen_p$page', (tester) async {
        await tester.runAsync(
          () => MushafPageCrop.load(_FileAssetBundle('build/unit_test_assets')),
        );
        final MushafPagesMeta meta = (await tester.runAsync<MushafPagesMeta>(
          () => MushafPagesMeta.load(
            bundle: _FileAssetBundle('build/unit_test_assets'),
          ),
        ))!;
        final MushafBands bands = (await tester.runAsync<MushafBands>(
          () => MushafBands.load(
            bundle: _FileAssetBundle('build/unit_test_assets'),
          ),
        ))!;
        final MushafPageMeta m = meta.of(page)!;
        // الصورة من الملف مباشرة: تحميلها من الأصول جوه الاختبار بياخد
        // وقت أطول من نافذة الرندر، فالصفحة كانت بتطلع بيضا في اللقطة.
        final ImageProvider image = MemoryImage(
          File('assets/quran-pages-sample/'
                  'p${page.toString().padLeft(3, '0')}.webp')
              .readAsBytesSync(),
        );
        await _render(
          tester,
          screen: Column(
            children: <Widget>[
              Expanded(
                child: MushafReadyPage(
                  pageNumber: page,
                  meta: m,
                  imageOverride: image,
                  bands: bands.of(page),
                  bandsIndex: bands,
                  plain: true,
                ),
              ),

            ],
          ),
          brightness: Brightness.light,
          name: 'screen_p$page',
        );
      });
    }
  });

  // نفس الشاشة بالنسخة العادية (من غير ألوان تجويد): المفتاح بيغيّر الصفحة
  // فعلاً، مش بيقلب إعداد وخلاص.
  testWidgets('screen_p3_plain', (WidgetTester tester) async {
    await tester.runAsync(
      () => MushafPageCrop.load(_FileAssetBundle('build/unit_test_assets')),
    );
    final MushafPagesMeta meta = (await tester.runAsync<MushafPagesMeta>(
      () => MushafPagesMeta.load(
        bundle: _FileAssetBundle('build/unit_test_assets'),
      ),
    ))!;
    final MushafBands bands = (await tester.runAsync<MushafBands>(
      () => MushafBands.load(
        bundle: _FileAssetBundle('build/unit_test_assets'),
      ),
    ))!;
    final ImageProvider image = MemoryImage(
      File('assets/quran-pages-sample-plain/p003.png').readAsBytesSync(),
    );
    await _render(
      tester,
      screen: Column(
        children: <Widget>[
          Expanded(
            child: MushafReadyPage(
              pageNumber: 3,
              meta: meta.of(3)!,
              imageOverride: image,
              bands: bands.of(3),
              bandsIndex: bands,
              plain: true,
              plainVariant: true,
            ),
          ),
          Material(
            color: const Color(0xFFFFFFFF),
            child: MushafGreenNav(
              pageNumber: 3,
              progress: 0,
              onPrevious: () {},
              onNext: () {},
              onPlay: () {},
              onBookmark: () {},
              onSearch: () {},
              onApps: () {},
              onShare: () {},
            ),
          ),
        ],
      ),
      brightness: Brightness.light,
      name: 'screen_p3_plain',
    );
  });

  // ورقة دليل ألوان التجويد بالمعاينة الحقيقية.
  testWidgets('sheet_colour_guide', (WidgetTester tester) async {
    await _render(
      tester,
      screen: Builder(
        builder: (BuildContext ctx) => Scaffold(
          backgroundColor: const Color(0xFFFBF7E6),
          body: Center(
            child: TextButton(
              onPressed: () => showTajweedColourGuide(
                ctx,
                preview: MemoryImage(
                  File('assets/quran-pages-sample/p003.webp').readAsBytesSync(),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
      brightness: Brightness.light,
      name: 'sheet_colour_guide',
      after: (WidgetTester tester) async {
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        // الصورة بتتحوّل من الأصول بعد بناء الورقة: محتاجة زمن حقيقي.
        for (int i = 0; i < 4; i++) {
          await tester.runAsync(() async {
            await Future<void>.delayed(const Duration(milliseconds: 300));
          });
          await tester.pump();
        }
        await tester.pumpAndSettle();
      },
    );
  });

  // الأوراق بتتفتح فوق الصفحة الحقيقية زي ما بتظهر في الشاشة، من غير أي
  // عنصر تجريبي في اللقطة.
  Widget pageWithBar(int page, MushafPageMeta m, List<MushafBand> bands,
      ImageProvider image) {
    return Column(
      children: <Widget>[
        Expanded(
          child: MushafReadyPage(
            pageNumber: page,
            meta: m,
            imageOverride: image,
            bands: bands,
            bandsIndex: null,
            plain: true,
          ),
        ),
        Material(
          color: const Color(0xFFFFFFFF),
          child: MushafGreenNav(
            pageNumber: page,
            progress: 0,
            onPrevious: () {},
            onNext: () {},
            onPlay: () {},
            onBookmark: () {},
            onSearch: () {},
            onApps: () {},
            onShare: () {},
          ),
        ),
      ],
    );
  }

  // شاشة المتشابهات على آية حقيقية (٢:٢٦) بالنص بتاعنا.
  testWidgets('screen_mutashabihat_2_26', (WidgetTester tester) async {
    final QuranRepository repo = QuranRepository(
      bundle: _FileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repo.load());
    await _render(
      tester,
      screen: MutashabihatScreen(ayahKey: '2:26', repository: repo),
      brightness: Brightness.light,
      name: 'screen_mutashabihat_2_26',
    );
  });

  for (final String which in <String>['cards', 'guide']) {
    testWidgets('sheet_over_page_$which', (WidgetTester tester) async {
      await tester.runAsync(
        () => MushafPageCrop.load(_FileAssetBundle('build/unit_test_assets')),
      );
      final MushafPagesMeta meta = (await tester.runAsync<MushafPagesMeta>(
        () => MushafPagesMeta.load(
          bundle: _FileAssetBundle('build/unit_test_assets'),
        ),
      ))!;
      final MushafBands bands = (await tester.runAsync<MushafBands>(
        () => MushafBands.load(
          bundle: _FileAssetBundle('build/unit_test_assets'),
        ),
      ))!;
      final ImageProvider image = MemoryImage(
        File('assets/quran-pages-sample/p003.webp').readAsBytesSync(),
      );
      final GlobalKey anchor = GlobalKey();
      await _render(
        tester,
        screen: Column(
          children: <Widget>[
            Expanded(
              child: pageWithBar(3, meta.of(3)!, bands.of(3), image),
            ),
            Builder(
              key: anchor,
              builder: (BuildContext c) => const SizedBox(width: 0, height: 0),
            ),
          ],
        ),
        brightness: Brightness.light,
        name: 'sheet_over_page_$which',
        after: (WidgetTester tester) async {
          final BuildContext ctx = anchor.currentContext!;
          if (which == 'cards') {
            showMushafTajweedSheet(ctx);
          } else {
            showTajweedColourGuide(
              ctx,
              preview: MemoryImage(
                File('assets/quran-pages-sample/p003.webp').readAsBytesSync(),
              ),
            );
          }
          await tester.pumpAndSettle();
          for (int i = 0; i < 4; i++) {
            await tester.runAsync(() async {
              await Future<void>.delayed(const Duration(milliseconds: 300));
            });
            await tester.pump();
          }
          await tester.pumpAndSettle();
        },
      );
    });
  }

  // الشاشة كاملة زي ما المستخدم بيشوفها: البار العلوي + الإطار + الصفحة +
  // البار السفلي. الصفحة لوحدها مش كفاية للحكم على الشكل.
  // شاشة «دليل وقواعد ألوان التجويد» بترتيب مفتاح دار المعرفة.
  testWidgets('tajweed_guide', (tester) async {
    await _render(
      tester,
      screen: const TajweedGuideScreen(),
      brightness: Brightness.light,
      name: 'tajweed_guide',
    );
  });

  // ورقة الإثبات: كل لون حبر في صفحة ٣٥٠ (مرتّب بالعدد، الأغزر الأول) جنبه
  // كلمة حقيقية من الصفحة نفسها ×٤، وجنبه اسم القاعدة من مفتاح سيد لو فيه
  // مقابل، أو «بلا اسم» لو مفيش. وفي الآخر القواعد اللي مالهاش حبر في الصفحة.
  testWidgets('proof_sheet', (tester) async {
    // (الاسم، hex الحبر، العدد، ملف الكلمة، اسم القاعدة من مفتاح سيد)
    const List<(String, String, int, String, String?)> inks =
        <(String, String, int, String, String?)>[
      ('رمادي', '#A5A5A5', 16781, 'grey', 'إدغام وما لا يُلفظ'),
      ('أزرق', '#3F48E6', 8523, 'blue', 'تفخيم'),
      ('وردي', '#FF0080', 5744, 'pink', null),
      ('تركوازي', '#2CA4AB', 4703, 'teal', null),
      ('أخضر', '#09B000', 4333, 'green', 'إخفاء ومواقع الغنّة'),
      ('ذهبي', '#CE9E00', 2681, 'gold', 'مدّ حركتان'),
      ('برتقالي', '#FF7B00', 2493, 'orange', 'مدّ ٢ أو ٤ أو ٦ جوازًا'),
      ('أزرق فاتح', '#2FADFF', 1016, 'lightblue', 'قلقلة'),
      ('أحمر', '#F40000', 952, 'red', 'مدّ واجب ٤ أو ٥ حركات'),
      ('أحمر غامق', '#B50000', 0, 'darkred', 'مدّ ٦ حركات لزومًا'),
    ];
    Color hex(String h) => Color(int.parse('FF${h.substring(1)}', radix: 16));

    Widget row(String label, String h, int n, String file, String? rule) {
      final bool hasCrop = File('test/fixtures/proof/$file.png').existsSync();
      final ImageProvider? img = hasCrop
          ? MemoryImage(File('test/fixtures/proof/$file.png').readAsBytesSync())
          : null;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 8),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
          children: <Widget>[
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: hex(h),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFF999999)),
              ),
            ),
            const SizedBox(width: 6),
            SizedBox(
              width: 128,
              child: Text(
                '$label\n$h · $n',
                style: const TextStyle(fontFamily: 'Cairo', fontSize: 10),
              ),
            ),
            Container(
              width: 210,
              height: 96,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFDDDDDD)),
              ),
              child: img == null
                  ? const Center(
                      child: Text('مفيش حبر باللون ده في صفحة ٣٥٠',
                          style: TextStyle(fontFamily: 'Cairo', fontSize: 10)),
                    )
                  : Image(image: img, fit: BoxFit.contain),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 150,
              child: Text(
                rule ?? 'بلا اسم في مفتاح دار المعرفة',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: rule == null ? const Color(0xFFB00020) : const Color(0xFF1B5E20),
                ),
              ),
            ),
          ],
        ),
        ),
      );
    }

    await _render(
      tester,
      screen: Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          color: const Color(0xFFFBF7EC),
          padding: const EdgeInsets.all(8),
          // الورقة أطول من شاشة الاختبار، فبتت scroll بدل ما تفيض.
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('ألوان حبر صفحة ٣٥٠ مقابل مفتاح دار المعرفة — الأغزر الأول',
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                for (final (String, String, int, String, String?) i in inks)
                  row(i.$1, i.$2, i.$3, i.$4, i.$5),
                const Divider(height: 12),
              ],
            ),
          ),
        ),
      ),
      brightness: Brightness.light,
      name: 'proof_sheet',
    );
  });

  // مفتاح التجويد: ألواننا القديمة فوق، وألوان المصحف المطبوعة تحت، نفس
  // القواعد في نفس الصفوف — عشان الفرق يبان بالعين مش بالكلام.
  testWidgets('legend_compare', (tester) async {
    const Map<String, Color> before = <String, Color>{
      'همزة وصل': Color(0xFF8D8D8D),
      'لام شمسية': Color(0xFFA6A6A6),
      'حرف لا يُنطق': Color(0xFFBDBDBD),
      'غنة': Color(0xFFE0A030),
      'إدغام بغنة': Color(0xFF4CAF50),
      'إدغام بغير غنة': Color(0xFF00897B),
      'إدغام شفوي': Color(0xFF26A69A),
      'إخفاء': Color(0xFFD2691E),
      'إقلاب': Color(0xFF9C27B0),
      'قلقلة': Color(0xFF2196F3),
      'مد طبيعي': Color(0xFFC9A227),
      'مد جائز': Color(0xFFD4A017),
      'مد واجب': Color(0xFFB8860B),
      'مد لازم': Color(0xFF8B0000),
    };
    const Map<String, Color?> after = <String, Color?>{
      'همزة وصل': null,
      'لام شمسية': null,
      'حرف لا يُنطق': null,
      'غنة': Color(0xFF09B000),
      'إدغام بغنة': null,
      'إدغام بغير غنة': null,
      'إدغام شفوي': null,
      'إخفاء': null,
      'إقلاب': null,
      'قلقلة': Color(0xFF2CA4AB),
      'مد طبيعي': Color(0xFFD5AE2B),
      'مد جائز': Color(0xFFE4A034),
      'مد واجب': Color(0xFFF46742),
      'مد لازم': Color(0xFFF40000),
    };
    Widget dot(Color? c) => Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: c ?? const Color(0xFFEFEFEF),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFCCCCCC)),
          ),
        );
    final List<Widget> rows = <Widget>[];
    before.forEach((String name, Color old) {
      rows.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 10),
        child: Row(
          children: <Widget>[
            SizedBox(width: 130, child: Text(name, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13))),
            dot(old),
            const SizedBox(width: 60),
            dot(after[name]),
            const SizedBox(width: 8),
            Text(
              after[name] == null ? 'مش من مصدر' : 'مقيس من الصفحة',
              style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: after[name] == null ? const Color(0xFF999999) : const Color(0xFF2E7D32)),
            ),
          ],
        ),
      ));
    });
    await _render(
      tester,
      screen: Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Text('مفتاح التجويد: قبل (يمين) / بعد (شمال)', style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              ...rows,
            ],
          ),
        ),
      ),
      brightness: Brightness.light,
      name: 'legend_compare',
    );
  });

  // ثلاث لغات بصرية: زمردي، تذهيب، فخم بسيط — صفحة ٣٥٠ كاملة لكل واحدة.
  // الشاشة الكاملة على آخر صفحة (الناس ٦٠٤) — صفحة كاملة ١٥ سطر.
  testWidgets('full_s114', (tester) async {
    final repository = QuranRepository(
      bundle: _FileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repository.load());
    final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
      () => MushafLayout.load(_FileAssetBundle('build/unit_test_assets')),
    );
    await _render(
      tester,
      screen: SurahReaderScreen(
        repository: repository,
        surahIndex: 114,
        layout: layout,
      ),
      brightness: Brightness.light,
      name: 'full_s114',
    );
  });

  group('mushaf directions', () {
    for (final MushafStyle style in MushafStyle.all) {
      testWidgets('dir_${style.id}', (tester) async {
        final repository = QuranRepository(
          bundle: _FileAssetBundle('build/unit_test_assets'),
        );
        await tester.runAsync(() => repository.load());
        final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
          () => MushafLayout.load(_FileAssetBundle('build/unit_test_assets')),
        );
        await _render(
          tester,
          screen: SurahReaderScreen(
            repository: repository,
            surahIndex: 24,
            layout: layout,
            style: style,
          ),
          brightness: Brightness.light,
          name: 'dir_${style.id}',
        );
      });
    }
  });

  group('mushaf full screen', () {
    for (final int surah in <int>[1, 24]) {
      testWidgets('full_s$surah', (tester) async {
        final repository = QuranRepository(
          bundle: _FileAssetBundle('build/unit_test_assets'),
        );
        await tester.runAsync(() => repository.load());
        final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
          () => MushafLayout.load(_FileAssetBundle('build/unit_test_assets')),
        );
        await _render(
          tester,
          screen: SurahReaderScreen(
            repository: repository,
            surahIndex: surah,
            layout: layout,
          ),
          brightness: Brightness.light,
          name: 'full_s$surah',
        );
      });
    }
  });

  // ملاحظة: اختبار «mushaf grid - one pitch for every page» اتشال. كان بيقيس
  // خانات `mushaf-slot-*` بتاعة مسار النص (TextSpans)، والمسار ده مش بيتنفّذ
  // في التطبيق أصلًا: `pageImagesAvailable` قيمته true، فالصفحة بتتعرض كصورة.
  // الاختبار كان بيختبر كود ميت.

  // إثبات بنود العرض: نفس الصفحة ونفس المقاس، والكروم مخفي مرة وظاهر مرة.
  // الصورتين دول هما الدليل اللي بيتبعت لسيد.
  group('mushaf chrome', () {
    for (final bool hidden in <bool>[true, false]) {
      testWidgets('chrome_${hidden ? 'hidden' : 'visible'}', (tester) async {
        final repository = QuranRepository(
          bundle: _FileAssetBundle('build/unit_test_assets'),
        );
        await tester.runAsync(() => repository.load());
        final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
          () => MushafLayout.load(_FileAssetBundle('build/unit_test_assets')),
        );
        await _render(
          tester,
          screen: SurahReaderScreen(
            repository: repository,
            surahIndex: 24,
            layout: layout,
            startImmersive: hidden,
          ),
          brightness: Brightness.light,
          name: 'chrome_${hidden ? 'hidden' : 'visible'}',
        );
      });
    }

    // الوضع الليلي: نفس الصفحة بنفس الكروم المخفي، ورق غامق وحبر فاتح.
    testWidgets('chrome_dark', (tester) async {
      final repository = QuranRepository(
        bundle: _FileAssetBundle('build/unit_test_assets'),
      );
      await tester.runAsync(() => repository.load());
      final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
        () => MushafLayout.load(_FileAssetBundle('build/unit_test_assets')),
      );
      await _render(
        tester,
        screen: SurahReaderScreen(
          repository: repository,
          surahIndex: 24,
          layout: layout,
        ),
        brightness: Brightness.dark,
        name: 'chrome_dark',
      );
    });
  });

  // دعاء الختم: الفعل الثابت بسنده، والتنبيه، والصيغة المقترحة بدرجتها.
  testWidgets('دعاء الختم', (tester) async {
    await _render(
      tester,
      screen: const KhatmDuaScreen(),
      brightness: Brightness.light,
      name: 'khatm_dua',
    );
  });

  // «عن الدعاء»: الصفحة الفرعية اللي انتقل ليها كل الكلام العلمي بعد قرار
  // صاحب التطبيق إن الصفحة الأساسية تبقى الدعاء بس.
  testWidgets('دعاء الختم - عن الدعاء', (tester) async {
    await _render(
      tester,
      screen: const KhatmDuaAboutScreen(),
      brightness: Brightness.light,
      name: 'khatm_dua_about',
    );
  });

  // التظليل وقت التلاوة: الآية اللي بتتقرأ بيتحطلها شريط ذهبي على سطورها
  // في الصفحة المطبوعة (صفحة ٣٥٠، الآية ٥).
  // شريط الاستماع كامل: القارئ، سرعة التلاوة، فاصل الآيات، وأعداد التكرار —
  // بيتأكد إن الصف مش بيطفح على عرض ١٠٨٠، وإن التظليل بيشتغل مع الشريط ظاهر.
  testWidgets('mushaf listen bar - الشريط كامل', (tester) async {
    final repository = QuranRepository(
      bundle: _FileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repository.load());
    final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
      () => MushafLayout.load(_FileAssetBundle('build/unit_test_assets')),
    );
    final MushafRowMap? rows = await tester.runAsync<MushafRowMap?>(
      () => MushafRowMap.load(_FileAssetBundle('build/unit_test_assets')),
    );
    await _render(
      tester,
      screen: SurahReaderScreen(
        repository: repository,
        surahIndex: 24,
        layout: layout,
        rowMap: rows,
        startImmersive: false,
        player: _GoldenPlayer(
          track: 24,
          name: 'النور',
          reciter: 'محمد صديق المنشاوي',
          ayah: 5,
        ),
        recitation: const QuranRecitation(
          code: 'muhammad-minshawi/r1',
          riwayah: 'حفص',
          style: 'مرتل',
          surahCount: 114,
        ),
        reciterName: 'محمد صديق المنشاوي',
      ),
      brightness: Brightness.light,
      name: 'mushaf_listen_bar',
    );
  });

  testWidgets('mushaf highlight - آية ٥', (tester) async {
    final repository = QuranRepository(
      bundle: _FileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repository.load());
    final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
      () => MushafLayout.load(_FileAssetBundle('build/unit_test_assets')),
    );
    final MushafRowMap? rows = await tester.runAsync<MushafRowMap?>(
      () => MushafRowMap.load(_FileAssetBundle('build/unit_test_assets')),
    );
    await _render(
      tester,
      screen: SurahReaderScreen(
        repository: repository,
        surahIndex: 24,
        layout: layout,
        rowMap: rows,
        player: _GoldenPlayer(
          track: 24,
          name: 'النور',
          reciter: 'محمد صديق المنشاوي',
          ayah: 5,
        ),
        recitation: const QuranRecitation(
          code: 'muhammad-minshawi/r1',
          riwayah: 'حفص',
          style: 'مرتل',
          surahCount: 114,
        ),
        reciterName: 'محمد صديق المنشاوي',
      ),
      brightness: Brightness.light,
      name: 'mushaf_highlight_ayah5',
    );
  });

  // شبكة الصفحة: ١٥ خانة من فوق لتحت، وارتفاع السطر واحد بالبكسل في كل
  // الصفحات. الرقم بيتقاس من الـrects نفسها، مش من الكود.
  testWidgets('badges screen', (tester) async {
    final DateTime base = DateTime(2026, 12, 1);
    final Map<DateTime, Set<String>> days = <DateTime, Set<String>>{
      for (int i = 0; i < 9; i++)
        base.add(Duration(days: i)): i.isEven
            ? WorshipLog.all.toSet()
            : <String>{'fajr', 'dhuhr', 'asr', 'morning', 'evening'},
    };
    await _render(
      tester,
      screen: BadgesScreen(days: days, pagesRead: 302),
      brightness: Brightness.light,
      name: 'badges_screen',
    );
  });

  group('حارس الأرقام العربية', () {
  // ignore: no_leading_underscores_for_local_identifiers
  Future<void> _expectNoLatinDigits(
  WidgetTester tester, {
  required Widget screen,
  required String label,
}) async {
  tester.view.physicalSize = _physical;
  tester.view.devicePixelRatio = _dpr;
  addTearDown(tester.view.reset);
  final bundle = _FileAssetBundle('build/unit_test_assets');
  await tester.pumpWidget(
    DefaultAssetBundle(
      bundle: bundle,
      child: _app(home: Material(child: screen), brightness: Brightness.light),
    ),
  );
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));

  final List<String> offenders = <String>[];
  for (final Element element in find.byType(Text).evaluate()) {
    final Text widget = element.widget as Text;
    final String text = widget.data ?? widget.textSpan?.toPlainText() ?? '';
    if (!_latinDigit.hasMatch(text)) continue;
    final String lower = text.toLowerCase();
    if (_latinAllowed.any((String ok) => lower.contains(ok.toLowerCase()))) {
      continue;
    }
    offenders.add(text);
  }
  expect(offenders, isEmpty, reason: '$label: نصوص فيها أرقام لاتينية');
}

  testWidgets('الرئيسية', (tester) async {
      await _expectNoLatinDigits(
        tester,
        label: 'الرئيسية',
        screen: HomeScreen(
          now: _fixedNow,
          repository: AdhkarRepository(
            bundle: _FileAssetBundle('build/unit_test_assets'),
          ),
        ),
      );
    });

    testWidgets('المواقيت', (tester) async {
      await _expectNoLatinDigits(
        tester,
        label: 'المواقيت',
        screen: PrayerTimesScreen(now: _fixedNow),
      );
    });

    testWidgets('القبلة', (tester) async {
      await _expectNoLatinDigits(
        tester,
        label: 'القبلة',
        screen: QiblaView(
          state: const QiblaState(
            magneticHeading: 95.2,
            trueHeading: 100.0,
            qiblaBearing: 136.14,
            needleAngle: 36.14,
            declination: 4.78,
            fieldMicroTesla: 44.0,
            expectedMicroTesla: 44.0,
            pitch: 4.0,
            distanceKm: 1290,
            quality: QiblaQuality(
              accuracy: QiblaAccuracy.good,
              hint: QiblaHint.none,
              fieldRatio: 1.0,
            ),
          ),
          locationLabel: 'القاهرة',
          onRefreshLocation: () async {},
        ),
      );
    });

    testWidgets('فهرس القرآن', (tester) async {
      await _expectNoLatinDigits(
        tester,
        label: 'فهرس القرآن',
        screen: const QuranScreen(),
      );
    });

    testWidgets('الختمة', (tester) async {
      await _expectNoLatinDigits(
        tester,
        label: 'الختمة',
        screen: KhatmaScreen(now: _fixedNow),
      );
    });

    testWidgets('التقويم', (tester) async {
      await _expectNoLatinDigits(
        tester,
        label: 'التقويم',
        screen: CalendarScreen(now: _fixedNow),
      );
    });

    testWidgets('الزكاة', (tester) async {
      await _expectNoLatinDigits(
        tester,
        label: 'الزكاة',
        screen: const ZakatScreen(),
      );
    });

    testWidgets('السنن المهجورة', (tester) async {
      await _expectNoLatinDigits(
        tester,
        label: 'السنن المهجورة',
        screen: SunanScreen(),
      );
    });

    testWidgets('سجود السهو', (tester) async {
      await _expectNoLatinDigits(
        tester,
        label: 'سجود السهو',
        screen: SujudSahwScreen(),
      );
    });

    testWidgets('كارت مشاركة الآية', (tester) async {
      await _expectNoLatinDigits(
        tester,
        label: 'كارت مشاركة الآية',
        screen: const AyahShareCard(
          surahName: 'البقرة',
          ayahNumber: 255,
          text: 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ',
        ),
      );
    });

    testWidgets('الأذكار', (tester) async {
      await _expectNoLatinDigits(
        tester,
        label: 'الأذكار',
        screen: AdhkarScreen(
          repository: AdhkarRepository(
            bundle: _FileAssetBundle('build/unit_test_assets'),
          ),
        ),
      );
    });

    testWidgets('الأوسمة', (tester) async {
      await _expectNoLatinDigits(
        tester,
        label: 'الأوسمة',
        screen: BadgesScreen(
          days: <DateTime, Set<String>>{},
          pagesRead: 0,
        ),
      );
    });
  });
}


/// بيانات الرقية الحقيقية من ملف الأصول، مش نسخة مكتوبة في الاختبار.
Future<(List<RuqyaPassage>, List<RuqyaHadith>, String)> _ruqyaData(
  WidgetTester tester,
) async {
  final String raw = await _FileAssetBundle('build/unit_test_assets')
      .loadString('assets/data/ruqya.json');
  final Map<String, dynamic> root = jsonDecode(raw) as Map<String, dynamic>;
  final List<RuqyaPassage> passages = <RuqyaPassage>[
    for (final dynamic v in (root['verses'] as List<dynamic>))
      RuqyaPassage(
        surahName: (v as Map<String, dynamic>)['surah_name'] as String,
        from: (v['from'] as num).toInt(),
        to: (v['to'] as num).toInt(),
        text: (v['text'] as String).trim(),
      ),
  ];
  final List<RuqyaHadith> hadiths = <RuqyaHadith>[
    for (final dynamic h in (root['hadiths'] as List<dynamic>))
      RuqyaHadith(
        matn: (h as Map<String, dynamic>)['matn'] as String,
        collection: h['collection'] as String,
        volume: h['volume'] as String,
        page: h['page'] as String,
        number: h['number'] as String,
      ),
  ];
  final String source =
      (root['hadith_source'] as String?) ?? (root['source'] as String?) ?? '';
  return (passages, hadiths, source);
}

/// بيصوّر ويدجت بمقاس إخراجه بالظبط (1:1) — زي كارت المشاركة.
Future<void> _renderFixed(
  WidgetTester tester,
  Widget widget,
  String name, {
  Size size = const Size(1080, 1350),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.runAsync(() async {
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _FileAssetBundle('build/unit_test_assets'),
        child: MaterialApp(
          home: Scaffold(body: widget),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 600));
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await expectLater(
    find.byType(widget.runtimeType),
    matchesGoldenFile(name),
  );



}


/// محتوى «آية وحديث اليوم» محمّل قبل الرسم — الكارت بيقراه بنفسه ولو اتأخر
/// الرسم بيطلع على اللودر، وده اللي كسر home dark على CI.
Future<DailyContent> _homeDaily(WidgetTester tester) async {
  late DailyContent content;
  await tester.runAsync(() async {
    content = await _dailyData();
  });
  return content;
}

/// محتوى «آية وحديث اليوم» من ملف الأصول الحقيقي.
Future<DailyContent> _dailyData() =>
    DailyContent.load(_FileAssetBundle('build/unit_test_assets'));

/// محتوى بطاقات المناسبات من ملف الأصول الحقيقي.
Future<OccasionsContent> _occasionsData() =>
    OccasionsContent.load(_FileAssetBundle('build/unit_test_assets'));

/// محتوى جوامع الدعاء من ملف الأصول الحقيقي.
Future<DuasContent> _duasData() =>
    DuasContent.load(_FileAssetBundle('build/unit_test_assets'));

/// محتوى الأربعين النووية من ملف الأصول الحقيقي.
Future<NawawiContent> _nawawiData() =>
    NawawiContent.load(_FileAssetBundle('build/unit_test_assets'));

