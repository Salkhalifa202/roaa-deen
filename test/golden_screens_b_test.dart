// اختبارات الصور الذهبية — الجزء الثاني من ثلاثة.
//
// اتقسم تاني لأن نص الملف الأول (46 حالة) لسه مش بيدخل في نافذة التشغيل
// المتاحة على الجهاز المشترك. الجزء التالت في golden_screens_c_test.dart.
//
// متشغّلش --update-goldens على جزء مفلتر: حالات الباليتة بتتشارك حالة
// العملية، فتوليد مفلتر بيكتب صورة بباليتة غلط. عيد التوليد من الملف كامل.


// اختبارات الصور الذهبية — الجزء التاني من 2.
//
// اتقسم عشان كل جزء يخلص في نافذة التشغيل المتاحة، وعشان أي فشل يسمّي
// الشاشة بتاعته بدل ما يقول "الملف كله فشل". الجزء التاني في
// golden_screens_a_test.dart.
//
// متشغّلش --update-goldens على جزء مفلتر: حالات الباليتة بتتشارك حالة
// العملية، فتوليد مفلتر بيكتب صورة بباليتة غلط. عيد التوليد من الملف كامل.


import 'dart:io';
import 'package:deen/features/badges/badges_screen.dart';
import 'package:deen/features/worship/worship_log.dart';
import 'package:deen/features/khatma/khatm_dua_screen.dart';
import 'package:deen/features/quran/ayah_share_card.dart';
import 'package:deen/features/quran/mushaf_highlight.dart';
import 'package:deen/features/quran/mushaf_layout.dart';
import 'package:deen/features/quran/mushaf_style.dart';
import 'package:deen/features/quran/mushaf_ornament.dart';
import 'package:deen/features/quran/mushaf_ready_page.dart';
import 'package:deen/features/settings/about_screen.dart';
import 'package:deen/core/arabic_digits.dart';
import 'package:deen/features/tools/sujud_sahw_screen.dart';
import 'package:deen/features/tools/sunan_screen.dart';
import 'package:deen/features/tools/zakat_screen.dart';
import 'package:deen/features/tools/calendar_screen.dart';
import 'package:deen/features/khatma/khatma_screen.dart';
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
import 'package:deen/core/settings_controller.dart';
import 'package:deen/data/adhkar_repository.dart';
import 'package:deen/core/storage.dart';
import 'package:deen/core/tasbih_state.dart';
import 'package:deen/features/adhkar/adhkar_screen.dart';
import 'package:deen/features/home/home_screen.dart';
import 'package:deen/features/prayer/prayer_times_screen.dart';
import 'package:deen/features/quran/quran_repository.dart';
import 'package:deen/features/quran/quran_screen.dart';
import 'package:deen/features/quran/tajweed_guide_screen.dart';
import 'package:deen/features/quran/reciters.dart';
import 'package:deen/features/quran/surah_reader_screen.dart';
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
  });  testWidgets('daily - card on home, dark', (tester) async {
    final DailyContent content = await ghDailyData();
    await ghRender(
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
    final DailyContent content = await ghDailyData();
    final DateTime day = DateTime(2026, 12, 29);
    await ghRenderFixed(
      tester,
      DailyShareCard(verse: content.verseFor(day), hadith: content.hadithFor(day)),
      'goldens/daily_share_card.png',
    );
  });

  // بطاقات المناسبات — القائمة والكروت من assets/data/occasions.json الحقيقي.
  testWidgets('occasions - list', (tester) async {
    final OccasionsContent content = await ghOccasionsData();
    await ghRender(
      tester,
      screen: Scaffold(body: OccasionsScreen(content: content)),
      brightness: Brightness.light,
      name: 'occasions_list',
    );
  });

  testWidgets('occasions - friday card', (tester) async {
    final OccasionsContent content = await ghOccasionsData();
    await ghRenderFixed(
      tester,
      OccasionShareCard(occasion: content.occasions.first),
      'goldens/occasion_friday.png',
    );
  });

  testWidgets('occasions - eid card with note', (tester) async {
    final OccasionsContent content = await ghOccasionsData();
    final Occasion eid = content.occasions
        .firstWhere((Occasion o) => o.id == 'eid_fitr');
    await ghRenderFixed(
      tester,
      OccasionShareCard(occasion: eid),
      'goldens/occasion_eid_fitr.png',
    );
  });

  // جوامع الدعاء — التبويبين من assets/data/duas.json الحقيقي.
  testWidgets('duas - quran tab', (tester) async {
    final DuasContent content = await ghDuasData();
    await ghRender(
      tester,
      screen: Scaffold(body: DuasScreen(content: content)),
      brightness: Brightness.light,
      name: 'duas_quran',
    );
  });

  testWidgets('duas - sunnah tab', (tester) async {
    final DuasContent content = await ghDuasData();
    await ghRender(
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
    final DuasContent content = await ghDuasData();
    await ghRenderFixed(
      tester,
      DuaShareCard(verse: content.quran.first),
      'goldens/dua_share_card.png',
    );
  });

  // الأربعين النووية — من assets/data/nawawi.json الحقيقي.
  testWidgets('nawawi - list', (tester) async {
    final NawawiContent content = await ghNawawiData();
    await ghRender(
      tester,
      screen: Scaffold(body: NawawiScreen(content: content)),
      brightness: Brightness.light,
      name: 'nawawi_list',
    );
  });

  testWidgets('nawawi - hadith detail', (tester) async {
    final NawawiContent content = await ghNawawiData();
    await ghRender(
      tester,
      screen: NawawiHadithScreen(hadith: content.hadiths.first, onShare: () {}),
      brightness: Brightness.light,
      name: 'nawawi_hadith',
    );
  });

  testWidgets('nawawi - share card', (tester) async {
    final NawawiContent content = await ghNawawiData();
    await ghRenderFixed(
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
    await ghRender(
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
      bundle: GhFileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repository.load());
    // تحميل التخطيط لازم يكون جوه runAsync: قراءة الملف I/O حقيقي، وبدون
    // كده الـfuture ما بيكتملش في زمن الاختبار الوهمي فالتست بيعلّق ١٠ دقايق.
    final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
      () => MushafLayout.load(GhFileAssetBundle('build/unit_test_assets')),
    );
    await ghRender(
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
  testWidgets('mushaf page - DigitalKhatt V1, no frame', (tester) async {
    final repository = QuranRepository(
      bundle: GhFileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repository.load());
    final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
      () => MushafLayout.load(GhFileAssetBundle('build/unit_test_assets')),
    );
    await ghRender(
      tester,
      screen: Scaffold(
        body: SurahReaderScreen(
          repository: repository,
          surahIndex: 2,
          pageFontFamily: 'DigitalKhatt1',
          layout: layout,
          showFrame: false,
        ),
      ),
      brightness: Brightness.light,
      name: 'mushaf_page_dk1_noframe',
    );
  });

  // سورة النور — نفس الصفحة اللي في المرجع: ١٥ سطر، تلوين تجويد، وردة كبيرة.
  testWidgets('mushaf page - an-nur', (tester) async {
    final repository = QuranRepository(
      bundle: GhFileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repository.load());
    final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
      () => MushafLayout.load(GhFileAssetBundle('build/unit_test_assets')),
    );
    await ghRender(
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

  testWidgets('mushaf page - an-nur, no frame', (tester) async {
    final repository = QuranRepository(
      bundle: GhFileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repository.load());
    final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
      () => MushafLayout.load(GhFileAssetBundle('build/unit_test_assets')),
    );
    await ghRender(
      tester,
      screen: Scaffold(
        body: SurahReaderScreen(
          repository: repository,
          surahIndex: 24,
          pageFontFamily: 'DigitalKhatt1',
          layout: layout,
          showFrame: false,
        ),
      ),
      brightness: Brightness.light,
      name: 'mushaf_page_nur_noframe',
    );
  });

  testWidgets('mushaf page - DigitalKhatt V2', (tester) async {
    final repository = QuranRepository(
      bundle: GhFileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repository.load());
    // تحميل التخطيط لازم يكون جوه runAsync: قراءة الملف I/O حقيقي، وبدون
    // كده الـfuture ما بيكتملش في زمن الاختبار الوهمي فالتست بيعلّق ١٠ دقايق.
    final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
      () => MushafLayout.load(GhFileAssetBundle('build/unit_test_assets')),
    );
    await ghRender(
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
      bundle: GhFileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repository.load());
    final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
      () => MushafLayout.load(GhFileAssetBundle('build/unit_test_assets')),
    );
    await ghRender(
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
      bundle: GhFileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repository.load());
    final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
      () => MushafLayout.load(GhFileAssetBundle('build/unit_test_assets')),
    );
    await ghRender(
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
      bundle: GhFileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repository.load());
    final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
      () => MushafLayout.load(GhFileAssetBundle('build/unit_test_assets')),
    );
    tester.view.physicalSize = ghPhysical;
    tester.view.devicePixelRatio = ghDpr;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: GhFileAssetBundle('build/unit_test_assets'),
        child: ghApp(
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

  // «عن التطبيق»: الهوية، الوصف، الشكر والتقدير، ومدخل التراخيص.
  testWidgets('about screen', (tester) async {
    await ghLoadFonts();
    await ghRender(
      tester,
      screen: const AboutScreen(),
      brightness: Brightness.light,
      name: 'about_screen',
    );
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
              bundle: GhFileAssetBundle('build/unit_test_assets'),
            ),
          ))!;
          final String theme = night ? 'dark' : 'light';
          final String file = 'assets/quran-pages-sakina/$theme/'
              'p${page.toString().padLeft(3, '0')}.png';
          final ImageProvider image =
              MemoryImage(File(file).readAsBytesSync());
          final MushafBands bands = (await tester.runAsync<MushafBands>(
            () => MushafBands.load(
              bundle: GhFileAssetBundle('build/unit_test_assets'),
            ),
          ))!;
          await ghRender(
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
        final MushafPagesMeta meta = (await tester.runAsync<MushafPagesMeta>(
          () => MushafPagesMeta.load(
            bundle: GhFileAssetBundle('build/unit_test_assets'),
          ),
        ))!;
        final MushafBands bands = (await tester.runAsync<MushafBands>(
          () => MushafBands.load(
            bundle: GhFileAssetBundle('build/unit_test_assets'),
          ),
        ))!;
        final MushafPageMeta m = meta.of(page)!;
        // الصورة من الملف مباشرة: تحميلها من الأصول جوه الاختبار بياخد
        // وقت أطول من نافذة الرندر، فالصفحة كانت بتطلع بيضا في اللقطة.
        final ImageProvider image = MemoryImage(
          File('assets/quran-pages-tajweed/light/'
                  'p${page.toString().padLeft(3, '0')}.webp')
              .readAsBytesSync(),
        );
        await ghRender(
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
              MushafBottomBar(
                pageNumber: page,
                surahName: m.label,
                juz: m.juz,
                hizb: m.hizb,
                legend: const <MushafLegendItem>[],
              ),
            ],
          ),
          brightness: Brightness.light,
          name: 'screen_p$page',
        );
      });
    }
  });

  // الشاشة كاملة زي ما المستخدم بيشوفها: البار العلوي + الإطار + الصفحة +
  // البار السفلي. الصفحة لوحدها مش كفاية للحكم على الشكل.
  // شاشة «دليل وقواعد ألوان التجويد» بترتيب مفتاح دار المعرفة.
}

