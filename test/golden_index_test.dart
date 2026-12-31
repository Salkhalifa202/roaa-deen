import 'dart:convert';
import 'dart:io';

import 'package:deen/core/settings_controller.dart';
import 'package:deen/core/storage.dart';
import 'package:deen/core/strings.dart';
import 'package:deen/core/tasbih_state.dart';
import 'package:deen/data/adhkar_repository.dart';
import 'package:deen/features/adhkar/adhkar_screen.dart';
import 'package:deen/features/asma/asma_screen.dart';
import 'package:deen/features/badges/badges_screen.dart';
import 'package:deen/features/duas/duas_content.dart';
import 'package:deen/features/duas/duas_screen.dart';
import 'package:deen/features/home/home_screen.dart';
import 'package:deen/features/khatma/khatma_screen.dart';
import 'package:deen/features/nawawi/nawawi_content.dart';
import 'package:deen/features/nawawi/nawawi_screen.dart';
import 'package:deen/features/occasions/occasions_content.dart';
import 'package:deen/features/occasions/occasions_screen.dart';
import 'package:deen/features/prayer/prayer_times_screen.dart';
import 'package:deen/features/quran/quran_audio_player.dart';
import 'package:deen/features/quran/quran_audio_source.dart';
import 'package:deen/features/quran/quran_downloads.dart';
import 'package:deen/features/quran/quran_repository.dart';
import 'package:deen/features/quran/quran_screen.dart';
import 'package:deen/features/quran/surah_index.dart';
import 'package:deen/features/ruqya/ruqya_screen.dart';
import 'package:deen/features/settings/settings_screen.dart';
import 'package:deen/features/tools/calendar_screen.dart';
import 'package:deen/features/tools/sujud_sahw_screen.dart';
import 'package:deen/features/tools/sunan_screen.dart';
import 'package:deen/features/tools/zakat_screen.dart';
import 'package:deen/features/worship/worship_log.dart';
import 'package:deen/theme/app_theme.dart';
import 'package:deen/theme/royal_ornament.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// صور الفهرس الملكي والأقسام: ١٠٨٠×٢٤٠٠ بكسل عند 2.75x — نفس مقاس صور
/// التطبيق الباقية (مساحة منطقية 393×873).
///
/// التشغيل:
///   flutter test --update-goldens test/golden_index_test.dart
const Size _physical = Size(1080, 2400);
const double _dpr = 2.75;

/// ٢٨ ديسمبر ٢٠٢٦، ٩:٣٠ صباحًا بتوقيت القاهرة — نفس اللحظة الثابتة في
/// الصور الباقية، عشان المواقيت والتواريخ ما تتغيّرش بين تشغيل وتشغيل.
final DateTime _fixedNow = DateTime(2026, 12, 28, 9, 30);

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> assets) async {
    final FontLoader loader = FontLoader(family);
    for (final String asset in assets) {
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
  await load('AmiriQuran', <String>['assets/fonts/AmiriQuran-Regular.ttf']);
  await load('DigitalKhatt1', <String>['assets/fonts/DigitalKhattV1.otf']);
  await load('DigitalKhatt2', <String>['assets/fonts/DigitalKhattV2.otf']);
  // خط أسماء السور: بدون تحميله هنا يطلع الاسم مربّعاً في الصور.
  await load('SurahName', <String>['assets/fonts/SurahName-Regular.ttf']);
  await load('ReemKufi', <String>[
    'assets/fonts/ReemKufi-Regular.ttf',
    'assets/fonts/ReemKufi-SemiBold.ttf',
  ]);

  final String? flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null) {
    final File icons = File(
      '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
    if (icons.existsSync()) {
      final FontLoader loader = FontLoader('MaterialIcons')
        ..addFont(Future<ByteData>.value(
          ByteData.view(icons.readAsBytesSync().buffer),
        ));
      await loader.load();
    }
  }
}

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

Widget _app({required Widget home, required Brightness brightness}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    themeMode: brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
    locale: const Locale('ar'),
    supportedLocales: const <Locale>[Locale('ar')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    builder: (BuildContext context, Widget? child) => Directionality(
      textDirection: TextDirection.rtl,
      child: child ?? const SizedBox.shrink(),
    ),
    home: home,
  );
}

Future<void> _render(
  WidgetTester tester, {
  required Widget screen,
  required String name,
  Brightness brightness = Brightness.light,
  Future<void> Function(WidgetTester tester)? after,
}) async {
  tester.view.physicalSize = _physical;
  tester.view.devicePixelRatio = _dpr;
  addTearDown(tester.view.reset);

  final _FileAssetBundle bundle = _FileAssetBundle('build/unit_test_assets');
  await tester.pumpWidget(
    DefaultAssetBundle(
      bundle: bundle,
      child: _app(home: screen, brightness: brightness),
    ),
  );
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));

  if (after != null) await after(tester);
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

/// قسم داخل هيكله الملكي كما يراه المستخدم: ورق، أركان، خرطوشة، وفاصل.
Widget _section(
  String title,
  Widget child, {
  String? titleFont,
  double? titleSize,
  FontWeight? titleWeight,
  bool band = false,
}) =>
    RoyalSectionScaffold(
      title: title,
      showBack: true,
      titleFont: titleFont,
      titleSize: titleSize,
      titleWeight: titleWeight,
      band: band,
      child: child,
    );

Future<QuranRepository> _repository(WidgetTester tester) async {
  final QuranRepository repository =
      QuranRepository(bundle: _FileAssetBundle('build/unit_test_assets'));
  await tester.runAsync(() => repository.load());
  return repository;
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

  group('فهرس السور', () {
    testWidgets('تاب السور', (tester) async {
      final QuranRepository repository = await _repository(tester);
      late Directory temp;
      late QuranDownloads downloads;
      await tester.runAsync(() async {
        temp = await Directory.systemTemp.createTemp('golden_index_audio');
        downloads = QuranDownloads(
          source: _IndexAudioSource(),
          storage: QuranAudioStorage(temp),
        );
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
            offlineSurahs: const <int>{67},
            player: _IndexPlayer(
              track: 2,
              name: 'البقرة',
              reciter: 'محمد صديق المنشاوي',
            ),
          ),
        ),
        name: 'index_surahs',
      );
    });

    testWidgets('تاب السور — باليتة أبيض وأخضر', (tester) async {
      RoyalPalette.active = RoyalPaletteId.white;
      addTearDown(() => RoyalPalette.active = RoyalPaletteId.cream);
      final QuranRepository repository = await _repository(tester);
      late Directory temp;
      late QuranDownloads downloads;
      await tester.runAsync(() async {
        temp = await Directory.systemTemp.createTemp('golden_index_white');
        downloads = QuranDownloads(
          source: _IndexAudioSource(),
          storage: QuranAudioStorage(temp),
        );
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
            offlineSurahs: const <int>{67},
            player: _IndexPlayer(
              track: 2,
              name: 'البقرة',
              reciter: 'محمد صديق المنشاوي',
            ),
          ),
        ),
        name: 'index_surahs_white',
      );
    });

    testWidgets('تاب السور — أرضية بيضاء وذهبي', (tester) async {
      RoyalPalette.active = RoyalPaletteId.whitePaper;
      addTearDown(() => RoyalPalette.active = RoyalPaletteId.cream);
      final QuranRepository repository = await _repository(tester);
      late Directory temp;
      late QuranDownloads downloads;
      await tester.runAsync(() async {
        temp = await Directory.systemTemp.createTemp('golden_index_wp');
        downloads = QuranDownloads(
          source: _IndexAudioSource(),
          storage: QuranAudioStorage(temp),
        );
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
            offlineSurahs: const <int>{67},
            player: _IndexPlayer(
              track: 2,
              name: 'البقرة',
              reciter: 'محمد صديق المنشاوي',
            ),
          ),
        ),
        name: 'index_surahs_whitepaper',
      );
    });

    testWidgets('تاب الأجزاء', (tester) async {
      final QuranRepository repository = await _repository(tester);
      await _render(
        tester,
        screen: Scaffold(body: QuranScreen(repository: repository)),
        name: 'index_juzs',
        after: (WidgetTester tester) async {
          await tester.tap(find.text(S.juzsTab));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
        },
      );
    });

    testWidgets('تاب الأحزاب', (tester) async {
      final QuranRepository repository = await _repository(tester);
      await _render(
        tester,
        screen: Scaffold(body: QuranScreen(repository: repository)),
        name: 'index_hizbs',
        after: (WidgetTester tester) async {
          await tester.tap(find.text(S.hizbsTab));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
        },
      );
    });

    testWidgets('تاب الأرباع', (tester) async {
      final QuranRepository repository = await _repository(tester);
      await _render(
        tester,
        screen: Scaffold(body: QuranScreen(repository: repository)),
        name: 'index_rubs',
        after: (WidgetTester tester) async {
          await tester.tap(find.text(S.rubsTab));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
        },
      );
    });
  });

  group('الرئيسية', () {
    testWidgets('نهاري', (tester) async {
      await _render(
        tester,
        screen: Scaffold(
          body: HomeScreen(
            now: _fixedNow,
            repository: AdhkarRepository(
              bundle: _FileAssetBundle('build/unit_test_assets'),
            ),
          ),
        ),
        name: 'index_home_light',
      );
    });

    testWidgets('داكن', (tester) async {
      await _render(
        tester,
        screen: Scaffold(
          body: HomeScreen(
            now: _fixedNow,
            repository: AdhkarRepository(
              bundle: _FileAssetBundle('build/unit_test_assets'),
            ),
          ),
        ),
        brightness: Brightness.dark,
        name: 'index_home_dark',
      );
    });


    testWidgets('أسفل الرئيسية — بطاقات الأقسام', (WidgetTester tester) async {
      await _render(
        tester,
        screen: Scaffold(
          body: HomeScreen(
            now: _fixedNow,
            repository: AdhkarRepository(
              bundle: _FileAssetBundle('build/unit_test_assets'),
            ),
          ),
        ),
        name: 'index_home_bottom',
        after: (WidgetTester tester) async {
          for (int i = 0; i < 14; i++) {
            await tester.drag(
              find.byType(ListView).first,
              const Offset(0, -1500),
            );
            await tester.pump();
          }
          await tester.pump(const Duration(milliseconds: 200));
        },
      );
    });
  });

  group('الأقسام', () {
    testWidgets('الأذكار', (tester) async {
      await _render(
        tester,
        screen: _section(
          S.navAdhkar,
          band: true,
          AdhkarScreen(
            repository: AdhkarRepository(
              bundle: _FileAssetBundle('build/unit_test_assets'),
            ),
          ),
        ),
        name: 'index_adhkar',
      );
    });

    testWidgets('الرقية', (tester) async {
      final (List<RuqyaPassage>, List<RuqyaHadith>, String) data =
          await _ruqyaData();
      await _render(
        tester,
        screen: _section(
          S.ruqyaTitle,
          RuqyaScreen(
            passages: data.$1,
            hadiths: const <RuqyaHadith>[],
            source: data.$3,
          ),
        ),
        name: 'index_ruqya',
      );
    });

    testWidgets('أسماء الله الحسنى', (tester) async {
      late AsmaData data;
      await tester.runAsync(() async {
        data = await AsmaData.load(_FileAssetBundle('build/unit_test_assets'));
      });
      await _render(
        tester,
        screen: _section(
          S.asmaTitle,
          AsmaScreen(data: data),
        ),
        name: 'index_asma',
      );
    });

    testWidgets('جوامع الدعاء', (tester) async {
      final DuasContent content = await DuasContent.load(
        _FileAssetBundle('build/unit_test_assets'),
      );
      await _render(
        tester,
        screen: _section(S.duasTitle, DuasScreen(content: content)),
        name: 'index_duas',
      );
    });

    testWidgets('الأربعون النووية', (tester) async {
      final NawawiContent content = await NawawiContent.load(
        _FileAssetBundle('build/unit_test_assets'),
      );
      await _render(
        tester,
        screen: _section(S.nawawiTitle, NawawiScreen(content: content)),
        name: 'index_nawawi',
      );
    });

    testWidgets('بطاقات المناسبات', (tester) async {
      final OccasionsContent content = await OccasionsContent.load(
        _FileAssetBundle('build/unit_test_assets'),
      );
      await _render(
        tester,
        screen: _section(S.occasionsTitle, OccasionsScreen(content: content)),
        name: 'index_occasions',
      );
    });

    testWidgets('الختمة', (tester) async {
      await _render(
        tester,
        screen: _section(S.khatmaTitle, KhatmaScreen(now: _fixedNow)),
        name: 'index_khatma',
      );
    });

    testWidgets('المواقيت', (tester) async {
      await _render(
        tester,
        screen: _section(S.navPrayer, band: true, PrayerTimesScreen(now: _fixedNow)),
        name: 'index_prayer',
      );
    });

    testWidgets('التقويم', (tester) async {
      await _render(
        tester,
        screen: _section(S.calendarTitle, band: true, CalendarScreen(now: _fixedNow)),
        name: 'index_calendar',
      );
    });

    testWidgets('الزكاة', (tester) async {
      await _render(
        tester,
        screen: _section(S.zakatTitle, const ZakatScreen()),
        name: 'index_zakat',
      );
    });

    testWidgets('السنن المهجورة', (tester) async {
      await _render(
        tester,
        screen: _section(S.sunanTitle, const SunanScreen()),
        name: 'index_sunan',
      );
    });

    testWidgets('سجود السهو', (tester) async {
      await _render(
        tester,
        screen: _section(S.sujudTitle, const SujudSahwScreen()),
        name: 'index_sujud',
      );
    });

    testWidgets('الأوسمة', (tester) async {
      final DateTime base = DateTime(2026, 12, 1);
      final Map<DateTime, Set<String>> days = <DateTime, Set<String>>{
        for (int i = 0; i < 9; i++)
          base.add(Duration(days: i)): i.isEven
              ? WorshipLog.all.toSet()
              : <String>{'fajr', 'dhuhr', 'asr', 'morning', 'evening'},
      };
      await _render(
        tester,
        screen: _section(
          S.badgesTitle,
          BadgesScreen(days: days, pagesRead: 302),
        ),
        name: 'index_badges',
      );
    });

    testWidgets('الإعدادات', (tester) async {
      await _render(
        tester,
        // الإعدادات بتحطّ خرطوشتها بنفسها جوه الجسم، فالهيكل هنا بيدّيها
        // الورق والأركان بس من غير خرطوشة تانية (كانت بتطلع مرتين).
        screen: Scaffold(
          body: RoyalPaper(
            child: SafeArea(
              bottom: false,
              child: const SettingsScreen(),
            ),
          ),
        ),
        name: 'index_settings',
      );
    });
  });
  group('بيانات الفهرس', () {
    testWidgets('صفحة كل سورة مطابقة لتخطيط المصحف', (WidgetTester tester) async {
      // قراءة ملف بحجم ١٫٦ ميجا لازم تكون في زمن حقيقي، وإلا الاختبار بيعلّق.
      late String raw;
      await tester.runAsync(() async {
        raw = await _FileAssetBundle('build/unit_test_assets')
            .loadString('assets/quran/mushaf_layout.json');
      });
      final Map<String, dynamic> root = jsonDecode(raw) as Map<String, dynamic>;
      final Map<int, int> derived = <int, int>{};
      for (final dynamic page in (root['pages'] as List<dynamic>)) {
        final Map<String, dynamic> p = page as Map<String, dynamic>;
        for (final dynamic line in (p['l'] as List<dynamic>)) {
          if (line is! Map<String, dynamic>) continue;
          if (line['t'] != 'surah_name') continue;
          final int? number = (line['s'] as num?)?.toInt();
          if (number == null) continue;
          derived.putIfAbsent(number, () => (p['p'] as num).toInt());
        }
      }
      expect(derived.length, 114);
      expect(surahStartPages.length, 114);
      for (int n = 1; n <= 114; n++) {
        expect(surahStartPages[n], derived[n], reason: 'سورة $n');
      }
    });

    test('وصلة اسم السورة لكل سورة', () {
      expect(surahGlyph(1), 'surah001');
      expect(surahGlyph(102), 'surah102');
      expect(surahGlyph(114), 'surah114');
    });

    test('صيغة عدد الآيات', () {
      expect(ayahsLabel(1), 'آية واحدة');
      expect(ayahsLabel(2), 'آيتان');
      expect(ayahsLabel(7), '٧ آيات');
      expect(ayahsLabel(286), '٢٨٦ آية');
    });
  });
}

Future<(List<RuqyaPassage>, List<RuqyaHadith>, String)> _ruqyaData() async {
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

/// مشغّل مزيّف: الشريط السفلي لازم يبان في صورة الفهرس.
class _IndexPlayer extends QuranPlayer {
  @override
  AyahGap get ayahGap => AyahGap.none;

  @override
  Future<void> setAyahGap(AyahGap gap) async {}

  @override
  double get speed => 1;

  @override
  Future<void> setSpeed(double value) async {}

  _IndexPlayer({
    required this.track,
    required this.name,
    required this.reciter,
  });

  final int track;
  final String name;
  final String reciter;

  @override
  bool get isRange => false;

  @override
  int? get currentAyah => null;

  @override
  bool get playing => true;

  @override
  bool get hasTrack => true;

  @override
  Duration get position => const Duration(minutes: 2, seconds: 39);

  @override
  Duration? get duration => const Duration(minutes: 12, seconds: 34);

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
  Future<void> playRange(
    String recitationCode, {
    required int surah,
    required String surahName,
    required String reciterName,
    required List<String> urls,
    required List<int> ayahs,
  }) async {}

  @override
  Future<void> toggle() async {}

  @override
  Future<void> seek(Duration position) async {}

  @override
  Future<void> stop() async {}
}

class _IndexAudioSource implements QuranAudioSource {
  @override
  Future<SurahAudioFile> surahFile(String recitationCode, int surah) async =>
      SurahAudioFile(url: 'https://example.test/$recitationCode/$surah.mp3');

  @override
  Future<int?> remoteSize(String url) async => null;

  @override
  Future<AudioDownloadStream> open(String url, {int fromByte = 0}) async =>
      throw UnimplementedError();}
