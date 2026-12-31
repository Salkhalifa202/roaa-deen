// اختبارات الصور الذهبية — الجزء الأول من 2.
//
// اتقسم عشان كل جزء يخلص في نافذة التشغيل المتاحة، وعشان أي فشل يسمّي
// الشاشة بتاعته بدل ما يقول "الملف كله فشل". الجزء التاني في
// golden_screens_b_test.dart.
//
// متشغّلش --update-goldens على جزء مفلتر: حالات الباليتة بتتشارك حالة
// العملية، فتوليد مفلتر بيكتب صورة بباليتة غلط. عيد التوليد من الملف كامل.


import 'dart:io';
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
import 'package:deen/features/adhkar/reader/dhikr_reader_screen.dart';
import 'package:deen/features/prayer/prayer_service.dart';
import 'package:deen/features/prayer/prayer_share_card.dart';
import 'package:deen/features/settings/adhan_settings_card.dart';
import 'package:deen/core/notifications.dart';
import 'package:deen/features/prayer/adhan_library.dart';
import 'package:deen/features/prayer/adhan_screen.dart';
import 'package:deen/features/prayer/adhan_sounds.dart';
import 'package:deen/features/quran/quran_downloads.dart';
import 'package:deen/features/quran/quran_repository.dart';
import 'package:deen/features/quran/quran_screen.dart';
import 'package:deen/features/quran/memorisation_screen.dart';
import 'package:deen/features/quran/surah_reader_screen.dart';
import 'package:deen/features/quran/tajweed.dart';
import 'package:deen/features/quran/tajweed_screen.dart';
import 'package:deen/features/tasbih/tasbih_screen.dart';
import 'package:deen/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'golden_harness.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await ghLoadFonts();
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
    await ghRender(
      tester,
      screen: Scaffold(
        body: HomeScreen(
          now: ghFixedNow,
          repository: AdhkarRepository(
            bundle: GhFileAssetBundle('build/unit_test_assets'),
          ),
        ),
      ),
      brightness: Brightness.light,
      name: 'home_light',
    );
  });

  testWidgets('home dark', (tester) async {
    await ghRender(
      tester,
      screen: Scaffold(
        body: HomeScreen(
          now: ghFixedNow,
          repository: AdhkarRepository(
            bundle: GhFileAssetBundle('build/unit_test_assets'),
          ),
        ),
      ),
      brightness: Brightness.dark,
      name: 'home_dark',
    );
  });

  testWidgets('tasbih light', (tester) async {
    await ghRender(
      tester,
      screen: const TasbihScreen(),
      brightness: Brightness.light,
      name: 'tasbih_light',
    );
  });

  testWidgets('tasbih dark', (tester) async {
    await ghRender(
      tester,
      screen: const TasbihScreen(),
      brightness: Brightness.dark,
      name: 'tasbih_dark',
    );
  });

  testWidgets('adhkar light', (tester) async {
    await ghRender(
      tester,
      screen: Scaffold(
        body: AdhkarScreen(
          repository: AdhkarRepository(
            bundle: GhFileAssetBundle('build/unit_test_assets'),
          ),
        ),
      ),
      brightness: Brightness.light,
      name: 'adhkar_light',
    );
  });

  testWidgets('adhkar dark', (tester) async {
    await ghRender(
      tester,
      screen: Scaffold(
        body: AdhkarScreen(
          repository: AdhkarRepository(
            bundle: GhFileAssetBundle('build/unit_test_assets'),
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
    await ghRender(
      tester,
      screen: Scaffold(
        body: AdhkarScreen(
          repository: AdhkarRepository(
            bundle: GhFileAssetBundle('build/unit_test_assets'),
          ),
        ),
      ),
      brightness: Brightness.light,
      name: 'adhkar_light_amiri_quran',
    );
  });

  testWidgets('share card', (tester) async {
    // أقصر ذكر له سطر مصدر — الطرف الأول من المدى، من الملف الحقيقي.
    final sample = await ghCardSample(shortest: true);
    await ghRenderCard(tester, sample.$1, sample.$2, 'goldens/share_card.png');
  });

  testWidgets('share card - longest dhikr', (tester) async {
    // أطول ذكر في الملف الحقيقي — الطرف التاني من المدى.
    final sample = await ghCardSample(shortest: false);
    await ghRenderCard(
      tester,
      sample.$1,
      sample.$2,
      'goldens/share_card_long.png',
    );
  });

  testWidgets('qibla good', (tester) async {
    await ghRenderQibla(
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
    await ghRenderQibla(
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
      bundle: GhFileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repository.load());
    await ghRender(
      tester,
      screen: SurahReaderScreen(repository: repository, surahIndex: 2),
      brightness: Brightness.light,
      name: 'quran_baqarah_light',
    );
  });

  testWidgets('home light bottom', (tester) async {
    await ghRender(
      tester,
      screen: Scaffold(
        body: HomeScreen(
          now: ghFixedNow,
          repository: AdhkarRepository(
            bundle: GhFileAssetBundle('build/unit_test_assets'),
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
    await ghRender(
      tester,
      screen: Scaffold(body: KhatmaScreen(now: ghFixedNow)),
      brightness: Brightness.light,
      name: 'khatma_screen',
    );
  });

  testWidgets('worship log card', (tester) async {
    await ghRender(
      tester,
      screen: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: WorshipCard(now: ghFixedNow),
        ),
      ),
      brightness: Brightness.light,
      name: 'worship_card',
    );
  });

  testWidgets('calendar screen', (tester) async {
    await ghRender(
      tester,
      screen: Scaffold(body: CalendarScreen(now: ghFixedNow)),
      brightness: Brightness.light,
      name: 'calendar_screen',
    );
  });

  testWidgets('zakat screen', (tester) async {
    await ghRender(
      tester,
      screen: const Scaffold(body: ZakatScreen()),
      brightness: Brightness.light,
      name: 'zakat_screen',
    );
  });

  testWidgets('sunan screen', (tester) async {
    await ghRender(
      tester,
      screen: Scaffold(body: SunanScreen()),
      brightness: Brightness.light,
      name: 'sunan_screen',
    );
  });

  testWidgets('sujud screen', (tester) async {
    await ghRender(
      tester,
      screen: Scaffold(body: SujudSahwScreen()),
      brightness: Brightness.light,
      name: 'sujud_screen',
    );
  });

  testWidgets('prayer light', (tester) async {
    await ghRender(
      tester,
      screen: Scaffold(body: PrayerTimesScreen(now: ghFixedNow)),
      brightness: Brightness.light,
      name: 'prayer_light',
    );
  });

  testWidgets('prayer dark', (tester) async {
    await ghRender(
      tester,
      screen: Scaffold(body: PrayerTimesScreen(now: ghFixedNow)),
      brightness: Brightness.dark,
      name: 'prayer_dark',
    );
  });

  testWidgets('prayer light bottom', (tester) async {
    await ghRender(
      tester,
      screen: Scaffold(body: PrayerTimesScreen(now: ghFixedNow)),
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
    await ghRender(
      tester,
      screen: Scaffold(body: PrayerTimesScreen(now: ghFixedNow)),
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
    await ghRenderFixed(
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
    await ghRenderFixed(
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
    await ghRender(
      tester,
      screen: DhikrReaderScreen(
        repository: AdhkarRepository(
          bundle: GhFileAssetBundle('build/unit_test_assets'),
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

    await ghRender(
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
      bundle: GhFileAssetBundle('build/unit_test_assets'),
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
      downloads = QuranDownloads(source: GhGoldenAudioSource(), storage: storage);
    });
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });
    await ghRender(
      tester,
      screen: Scaffold(
        body: QuranScreen(
          repository: repository,
          downloads: downloads,
          offlineSurahs: <int>{67},
          player: GhGoldenPlayer(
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
      bundle: GhFileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repository.load());
    // نص التجويد ملف كبير (٣.٧ ميجا) وبيتحمّل من الأصول: لازم زمن حقيقي.
    await tester.runAsync(() => TajweedText.load(GhFileAssetBundle('build/unit_test_assets')));
    await ghRender(
      tester,
      screen: TajweedScreen(repository: repository, surahIndex: 1),
      brightness: Brightness.light,
      name: 'quran_tajweed_fatiha',
    );
  });

  testWidgets('quran memorisation - وضع الحفظ', (tester) async {
    final repository = QuranRepository(
      bundle: GhFileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repository.load());
    final surah = repository.surah(1)!;
    await ghRender(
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
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(NotificationBridge.channel,
            (MethodCall call) async => null);
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(NotificationBridge.channel, null);
    });
    await SettingsController.instance.setAdhanBackground('dome');
    addTearDown(() => SettingsController.instance.setAdhanBackground('star'));

    await ghRender(
      tester,
      screen: AdhanScreen(
        prayerKey: 'maghrib',
        prayerLabel: 'المغرب',
        timeLabel: '5:03 م',
        playSound: false,
        now: ghFixedNow,
      ),
      brightness: Brightness.light,
      name: 'adhan_screen',
    );
  });

  testWidgets('adhan screen - arch background', (tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(NotificationBridge.channel,
            (MethodCall call) async => null);
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(NotificationBridge.channel, null);
    });
    await SettingsController.instance.setAdhanBackground('arch');
    addTearDown(() => SettingsController.instance.setAdhanBackground('star'));

    await ghRender(
      tester,
      screen: AdhanScreen(
        prayerKey: 'fajr',
        prayerLabel: 'الفجر',
        timeLabel: '٥:١٧ ص',
        playSound: false,
        now: ghFixedNow,
      ),
      brightness: Brightness.dark,
      name: 'adhan_screen_arch',
    );
  });

  testWidgets('adhan library - loaded', (tester) async {
    await ghRenderAdhanSettings(
      tester,
      AdhanLibrary.forTest(sounds: ghLibrarySoundsFromFixture(), offlineForTest: true),
      'adhan_library_loaded',
      scrollBy: 120,
    );
  });

  testWidgets('adhan library - downloaded', (tester) async {
    await ghRenderAdhanSettings(
      tester,
      AdhanLibrary.forTest(
        sounds: ghLibrarySoundsFromFixture(),
        downloaded: <String>{'lib:qassas'},
        offlineForTest: true,
      ),
      'adhan_library_downloaded',
      scrollBy: 120,
    );
  });

  testWidgets('adhan library - unreachable with a download', (tester) async {
    // الفهرس مش متاح، لكن فيه تسجيل متنزّل: لازم يفضل في القايمة ويشتغل.
    await ghRenderAdhanSettings(
      tester,
      AdhanLibrary.forTest(
        sounds: <AdhanSound>[],
        manifestSounds: <AdhanSound>[ghLibrarySoundsFromFixture().first],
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
    await ghRenderAdhanSettings(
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
    final String text =
        File('test/fixtures/tafsir_muyassar_2_255.txt').readAsStringSync();
    final TafsirRepository repository =
        TafsirRepository.forTest(<String, String>{'16_2_255': text});
    await ghRender(
      tester,
      screen: Scaffold(
        body: SizedBox(
          height: 1300,
          child: TafsirSheet(
            surah: 2,
            ayah: 255,
            surahName: 'البقرة',
            repository: repository,
          ),
        ),
      ),
      brightness: Brightness.light,
      name: 'tafsir_sheet',
    );
  });

  testWidgets('tafsir sheet - tabari scrolled to the end', (tester) async {
    // أطول نص عندنا: تفسير الطبري لآية الكرسي، 34,606 حرفًا. الصورة دي بعد
    // التمرير لآخر النص، عشان تثبت إن كله بيوصل، مش أوله بس.
    final String text =
        File('test/fixtures/tafsir_tabari_2_255.txt').readAsStringSync();
    final TafsirRepository repository =
        TafsirRepository.forTest(<String, String>{'15_2_255': text});
    await ghRender(
      tester,
      screen: Scaffold(
        body: SizedBox(
          height: 1300,
          child: TafsirSheet(
            surah: 2,
            ayah: 255,
            surahName: 'البقرة',
            repository: repository,
            initialEdition: 4,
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
    await ghRender(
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
        await ghRuqyaData(tester);
    await ghRender(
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
        await ghRuqyaData(tester);
    await ghRender(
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
      data = await AsmaData.load(GhFileAssetBundle('build/unit_test_assets'));
    });
    await ghRender(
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
      data = await AsmaData.load(GhFileAssetBundle('build/unit_test_assets'));
    });
    await ghRender(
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
      data = await AsmaData.load(GhFileAssetBundle('build/unit_test_assets'));
    });
    final AsmaName name = data.names.firstWhere((AsmaName n) => n.name == 'العزيز');
    await ghRender(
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
      data = await AsmaData.load(GhFileAssetBundle('build/unit_test_assets'));
    });
    final AsmaName name = data.names.firstWhere((AsmaName n) => n.name == 'الودود');
    await ghRender(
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
    final DailyContent content = await ghDailyData();
    await ghRender(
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

}
