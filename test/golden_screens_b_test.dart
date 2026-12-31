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
  });
  testWidgets('daily - card on home, dark', (tester) async {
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
  testWidgets('tajweed_guide', (tester) async {
    await ghRender(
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

    await ghRender(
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
    await ghRender(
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
      bundle: GhFileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repository.load());
    final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
      () => MushafLayout.load(GhFileAssetBundle('build/unit_test_assets')),
    );
    await ghRender(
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
          bundle: GhFileAssetBundle('build/unit_test_assets'),
        );
        await tester.runAsync(() => repository.load());
        final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
          () => MushafLayout.load(GhFileAssetBundle('build/unit_test_assets')),
        );
        await ghRender(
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
          bundle: GhFileAssetBundle('build/unit_test_assets'),
        );
        await tester.runAsync(() => repository.load());
        final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
          () => MushafLayout.load(GhFileAssetBundle('build/unit_test_assets')),
        );
        await ghRender(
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
          bundle: GhFileAssetBundle('build/unit_test_assets'),
        );
        await tester.runAsync(() => repository.load());
        final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
          () => MushafLayout.load(GhFileAssetBundle('build/unit_test_assets')),
        );
        await ghRender(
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
        bundle: GhFileAssetBundle('build/unit_test_assets'),
      );
      await tester.runAsync(() => repository.load());
      final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
        () => MushafLayout.load(GhFileAssetBundle('build/unit_test_assets')),
      );
      await ghRender(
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
    await ghRender(
      tester,
      screen: const KhatmDuaScreen(),
      brightness: Brightness.light,
      name: 'khatm_dua',
    );
  });

  // التظليل وقت التلاوة: الآية اللي بتتقرأ بيتحطلها شريط ذهبي على سطورها
  // في الصفحة المطبوعة (صفحة ٣٥٠، الآية ٥).
  // شريط الاستماع كامل: القارئ، سرعة التلاوة، فاصل الآيات، وأعداد التكرار —
  // بيتأكد إن الصف مش بيطفح على عرض ١٠٨٠، وإن التظليل بيشتغل مع الشريط ظاهر.
  testWidgets('mushaf listen bar - الشريط كامل', (tester) async {
    final repository = QuranRepository(
      bundle: GhFileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repository.load());
    final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
      () => MushafLayout.load(GhFileAssetBundle('build/unit_test_assets')),
    );
    final MushafRowMap? rows = await tester.runAsync<MushafRowMap?>(
      () => MushafRowMap.load(GhFileAssetBundle('build/unit_test_assets')),
    );
    await ghRender(
      tester,
      screen: SurahReaderScreen(
        repository: repository,
        surahIndex: 24,
        layout: layout,
        rowMap: rows,
        startImmersive: false,
        player: GhGoldenPlayer(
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
      bundle: GhFileAssetBundle('build/unit_test_assets'),
    );
    await tester.runAsync(() => repository.load());
    final MushafLayout? layout = await tester.runAsync<MushafLayout?>(
      () => MushafLayout.load(GhFileAssetBundle('build/unit_test_assets')),
    );
    final MushafRowMap? rows = await tester.runAsync<MushafRowMap?>(
      () => MushafRowMap.load(GhFileAssetBundle('build/unit_test_assets')),
    );
    await ghRender(
      tester,
      screen: SurahReaderScreen(
        repository: repository,
        surahIndex: 24,
        layout: layout,
        rowMap: rows,
        player: GhGoldenPlayer(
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
    await ghRender(
      tester,
      screen: BadgesScreen(days: days, pagesRead: 302),
      brightness: Brightness.light,
      name: 'badges_screen',
    );
  });

  group('حارس الأرقام العربية', () {
  // ignore: no_leading_underscores_for_local_identifiers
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

  testWidgets('الرئيسية', (tester) async {
      await ghExpectNoLatinDigits(
        tester,
        label: 'الرئيسية',
        screen: HomeScreen(
          now: ghFixedNow,
          repository: AdhkarRepository(
            bundle: GhFileAssetBundle('build/unit_test_assets'),
          ),
        ),
      );
    });

    testWidgets('المواقيت', (tester) async {
      await ghExpectNoLatinDigits(
        tester,
        label: 'المواقيت',
        screen: PrayerTimesScreen(now: ghFixedNow),
      );
    });

    testWidgets('فهرس القرآن', (tester) async {
      await ghExpectNoLatinDigits(
        tester,
        label: 'فهرس القرآن',
        screen: const QuranScreen(),
      );
    });

    testWidgets('الختمة', (tester) async {
      await ghExpectNoLatinDigits(
        tester,
        label: 'الختمة',
        screen: KhatmaScreen(now: ghFixedNow),
      );
    });

    testWidgets('التقويم', (tester) async {
      await ghExpectNoLatinDigits(
        tester,
        label: 'التقويم',
        screen: CalendarScreen(now: ghFixedNow),
      );
    });

    testWidgets('الزكاة', (tester) async {
      await ghExpectNoLatinDigits(
        tester,
        label: 'الزكاة',
        screen: const ZakatScreen(),
      );
    });

    testWidgets('السنن المهجورة', (tester) async {
      await ghExpectNoLatinDigits(
        tester,
        label: 'السنن المهجورة',
        screen: SunanScreen(),
      );
    });

    testWidgets('سجود السهو', (tester) async {
      await ghExpectNoLatinDigits(
        tester,
        label: 'سجود السهو',
        screen: SujudSahwScreen(),
      );
    });

    testWidgets('كارت مشاركة الآية', (tester) async {
      await ghExpectNoLatinDigits(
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
      await ghExpectNoLatinDigits(
        tester,
        label: 'الأذكار',
        screen: AdhkarScreen(
          repository: AdhkarRepository(
            bundle: GhFileAssetBundle('build/unit_test_assets'),
          ),
        ),
      );
    });

    testWidgets('الأوسمة', (tester) async {
      await ghExpectNoLatinDigits(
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
