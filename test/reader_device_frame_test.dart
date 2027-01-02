// اختبار بشكل الجهاز: ١٠٨٠×٢٤٠٠ مع شريط حالة حقيقي (٦٦ بكسل).
//
// السبب: كل الصور المرجعية بتترسم بشريط حالة صفر، فمش بتشوف أي تصادم مع
// الشريط. ثلاث عيوب وصلت للمستخدم كان أول واحد فيها (الترويسة المقصوصة)
// مستحيل يتشاف هنا. الاختبار ده بيقيس اللي المستخدم بيشوفه: الصفحة لازم
// تملأ الإطار، والشريط والترويسة لازم يكونوا موجودين.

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

const Size _physical = Size(1080, 2400);
const double _dpr = 2.75;
const double _statusBar = 66;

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

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> assets) async {
    final FontLoader loader = FontLoader(family);
    for (final String asset in assets) {
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }

  await load('Cairo', <String>['assets/fonts/Cairo-Regular.ttf']);
  await load('Amiri', <String>['assets/fonts/Amiri-Regular.ttf']);
  await load('SurahName', <String>['assets/fonts/SurahName-Regular.ttf']);
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadFonts();
  });

  testWidgets('الصفحة المرسومة بتملأ إطارها على مقاس جهاز حقيقي',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
    tester.view.physicalSize = _physical;
    tester.view.devicePixelRatio = _dpr;
    tester.view.padding = const FakeViewPadding(top: _statusBar);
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
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pump();
    }

    final Finder composition = find.byType(MushafPageComposition);
    expect(composition, findsOneWidget,
        reason: 'الصفحة ١ لازم تترسم بالتركيب، مش تقع على الصورة');

    final Rect rect = tester.getRect(composition);
    final double heightPhysical = rect.height * _dpr;
    final double widthPhysical = rect.width * _dpr;
    // ٢٣٠٧ هو إطار الصفحة. أي حاجة أقل بكتير معناها إن الصفحة عايمة في نص
    // الشاشة — وده اللي المستخدم شافه.
    expect(heightPhysical, greaterThan(2307 * 0.9),
        reason: 'ارتفاع الصفحة ${heightPhysical.round()} من ٢٣٠٧');
    expect(widthPhysical, greaterThan(1080 * 0.9),
        reason: 'عرض الصفحة ${widthPhysical.round()} من ١٠٨٠');
    expect(rect.top * _dpr, greaterThanOrEqualTo(_statusBar - 1),
        reason: 'الصفحة لازم تبدأ تحت شريط الحالة');

    // الشريط والترويسة: أول عيب شافه المستخدم.
    expect(find.byType(SurahBandStrip), findsOneWidget,
        reason: 'شريط السورة مش موجود');
    expect(find.textContaining('الجزء'), findsWidgets,
        reason: 'سطر الجزء والحزب مش موجود');
  });
}
