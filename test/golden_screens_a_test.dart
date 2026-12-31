// اختبارات الصور الذهبية — الجزء الأول من أربعة.
//
// اتقسم تاني لأن 47 حالة لسه مش بتدخل في نافذة التشغيل المتاحة.
//
// متشغّلش --update-goldens على جزء مفلتر: حالات الباليتة بتتشارك حالة
// العملية، فتوليد مفلتر بيكتب صورة بباليتة غلط. عيد التوليد من الملف كامل.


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
  });  testWidgets('home light', (tester) async {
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

}

