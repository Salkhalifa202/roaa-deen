// أدوات مشتركة لاختبارات الصور الذهبية.
//
// ليه الملف ده موجود: اختبارات الصور كانت كلها في ملف واحد بـ77 حالة، ومش
// بتخلص في نافذة التشغيل المتاحة. اتقسمت على ملفين (a وb)، وكل واحد بياخد
// الأدوات المشتركة من هنا.
//
// تحذير لأي حد بيعيد توليد الصور: متشغّلش اختبارات مفلترة مع
// --update-goldens. حالات الباليتة (cream/white/whitepaper) بتتشارك حالة
// العملية، فتشغيل جزء من الملف بيكتب صورة بباليتة غلط وتبان مقنعة.
// عيد التوليد من الملف كامل، وبص على البكسلات قبل الـcommit.


import 'dart:convert';
import 'dart:io';
import 'package:deen/features/ruqya/ruqya_screen.dart';
import 'package:deen/features/daily/daily_content.dart';
import 'package:deen/features/occasions/occasions_content.dart';
import 'package:deen/features/duas/duas_content.dart';
import 'package:deen/features/nawawi/nawawi_content.dart';
import 'package:deen/core/settings_controller.dart';
import 'package:deen/features/qibla/qibla_controller.dart';
import 'package:deen/features/qibla/qibla_screen.dart';
import 'package:deen/features/adhkar/reader/dhikr_share_card.dart';
import 'package:deen/features/settings/adhan_settings_card.dart';
import 'package:deen/core/notifications.dart';
import 'package:deen/data/models.dart';
import 'package:deen/features/prayer/adhan_library.dart';
import 'package:deen/features/prayer/adhan_sounds.dart';
import 'package:deen/features/quran/quran_audio_player.dart';
import 'package:deen/features/quran/quran_audio_source.dart';
import 'package:deen/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const Size ghPhysical = Size(1080, 2400);
const double ghDpr = 2.75;

Future<void> ghLoadFonts() async {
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
class GhFileAssetBundle extends CachingAssetBundle {
  GhFileAssetBundle(this.root);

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

Widget ghApp({required Widget home, required Brightness brightness}) {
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
final RegExp ghLatinDigit = RegExp(r'[0-9]');

/// النصوص اللي فيها أرقام لاتينية بحق: روابط ونسخ ومصادر أجنبية.
const List<String> ghLatinAllowed = <String>[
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
Future<void> ghExpectNoLatinDigits(
  WidgetTester tester, {
  required Widget screen,
  required String label,
}) async {
  tester.view.physicalSize = ghPhysical;
  tester.view.devicePixelRatio = ghDpr;
  addTearDown(tester.view.reset);
  final bundle = GhFileAssetBundle('build/unit_test_assets');
  await tester.pumpWidget(
    DefaultAssetBundle(
      bundle: bundle,
      child: ghApp(home: Material(child: screen), brightness: Brightness.light),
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
    if (!ghLatinDigit.hasMatch(text)) continue;
    final String lower = text.toLowerCase();
    if (ghLatinAllowed.any((String ok) => lower.contains(ok.toLowerCase()))) {
      continue;
    }
    offenders.add(text);
  }
  expect(offenders, isEmpty, reason: '$label: نصوص فيها أرقام لاتينية');
}

Future<void> ghRender(
  WidgetTester tester, {
  required Widget screen,
  required Brightness brightness,
  required String name,
  Future<void> Function(WidgetTester tester)? after,
}) async {
  tester.view.physicalSize = ghPhysical;
  tester.view.devicePixelRatio = ghDpr;
  addTearDown(tester.view.reset);

  final bundle = GhFileAssetBundle('build/unit_test_assets');
  await tester.pumpWidget(
    DefaultAssetBundle(
      bundle: bundle,
      child: ghApp(home: screen, brightness: brightness),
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
Future<(Dhikr, String)> ghCardSample({required bool shortest}) async {
  final bundle = GhFileAssetBundle('build/unit_test_assets');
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
Future<void> ghRenderCard(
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
        bundle: GhFileAssetBundle('build/unit_test_assets'),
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
class GhGoldenAudioSource implements QuranAudioSource {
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
class GhGoldenPlayer extends QuranPlayer {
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

  GhGoldenPlayer({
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
List<AdhanSound> ghLibrarySoundsFromFixture() {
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
Future<void> ghRenderAdhanSettings(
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

  tester.view.physicalSize = ghPhysical;
  tester.view.devicePixelRatio = ghDpr;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    DefaultAssetBundle(
      bundle: GhFileAssetBundle('build/unit_test_assets'),
      child: ghApp(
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
Future<void> ghRenderQibla(
  WidgetTester tester,
  QiblaState state,
  String name, {
  required Brightness brightness,
}) {
  return ghRender(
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
final DateTime ghFixedNow = DateTime(2026, 12, 28, 9, 30);



/// بيانات الرقية الحقيقية من ملف الأصول، مش نسخة مكتوبة في الاختبار.
Future<(List<RuqyaPassage>, List<RuqyaHadith>, String)> ghRuqyaData(
  WidgetTester tester,
) async {
  final String raw = await GhFileAssetBundle('build/unit_test_assets')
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
Future<void> ghRenderFixed(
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
        bundle: GhFileAssetBundle('build/unit_test_assets'),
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

/// محتوى «آية وحديث اليوم» من ملف الأصول الحقيقي.
Future<DailyContent> ghDailyData() =>
    DailyContent.load(GhFileAssetBundle('build/unit_test_assets'));

/// محتوى بطاقات المناسبات من ملف الأصول الحقيقي.
Future<OccasionsContent> ghOccasionsData() =>
    OccasionsContent.load(GhFileAssetBundle('build/unit_test_assets'));

/// محتوى جوامع الدعاء من ملف الأصول الحقيقي.
Future<DuasContent> ghDuasData() =>
    DuasContent.load(GhFileAssetBundle('build/unit_test_assets'));

/// محتوى الأربعين النووية من ملف الأصول الحقيقي.
Future<NawawiContent> ghNawawiData() =>
    NawawiContent.load(GhFileAssetBundle('build/unit_test_assets'));

