// ساعة الرئيسية لازم تتحرّك: الكارت والعداد والتواريخ كلهم بيقروا من `_now`،
// و`late final` كانت بتجمّدهم على وقت فتح التطبيق للأبد.

import 'dart:io';
import 'package:deen/core/storage.dart';
import 'package:deen/core/strings.dart';
import 'package:deen/data/adhkar_repository.dart';
import 'package:deen/features/home/home_screen.dart';
import 'package:deen/theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// الأصول بتتقرا من الملفات: rootBundle مش متاح جوه اختبار ويدجت.
class _FileAssetBundle extends CachingAssetBundle {
  _FileAssetBundle(this.root);

  final String root;

  @override
  Future<ByteData> load(String key) async {
    final File file = File('$root/$key');
    if (!file.existsSync()) throw FlutterError('asset not found: $key');
    return ByteData.view(file.readAsBytesSync().buffer);
  }
}

Future<void> _pumpHome(WidgetTester tester, DateTime Function() clock) async {
  tester.view.physicalSize = const Size(1080, 2800);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(DefaultAssetBundle(
    bundle: _FileAssetBundle('build/unit_test_assets'),
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: Scaffold(
        body: HomeScreen(
          clock: clock,
          repository: AdhkarRepository(
            bundle: _FileAssetBundle('build/unit_test_assets'),
          ),
        ),
      ),
    ),
  ));
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
}

/// الخطوط لازم تتحمّل صريح: اختبار الويدجت مش بيحمّل خطوط pubspec، والنص
/// بيرسم بخط احتياطي أعرض فيطلع تجاوز في الصفوف.
Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> files) async {
    final FontLoader loader = FontLoader(family);
    for (final String f in files) {
      loader.addFont(Future<ByteData>.value(
          ByteData.sublistView(File('assets/fonts/$f').readAsBytesSync())));
    }
    await loader.load();
  }

  await load('Cairo', <String>[
    'Cairo-Regular.ttf',
    'Cairo-Medium.ttf',
    'Cairo-SemiBold.ttf',
    'Cairo-Bold.ttf',
  ]);
  await load('Amiri', <String>['Amiri-Regular.ttf', 'Amiri-Bold.ttf']);
  await load('ReemKufi', <String>['ReemKufi-Regular.ttf', 'ReemKufi-SemiBold.ttf']);
  await load('ArefRuqaa', <String>['ArefRuqaa.ttf']);
  await load('Jomhuria', <String>['Jomhuria.ttf']);
  await load('Scheherazade', <String>['ScheherazadeNew-Regular.ttf']);
}

void main() {
  setUpAll(_loadFonts);

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
  });

  testWidgets('greeting follows the clock, not the launch time',
      (WidgetTester tester) async {
    DateTime now = DateTime(2027, 1, 2, 10, 0);
    await _pumpHome(tester, () => now);

    expect(find.text(S.greetingMorning), findsWidgets,
        reason: 'الشاشة ما عرضتش تحية الصبح');

    // نص دقيقة: نفس الدقيقة المعروضة، مفيش إعادة بناء ولا تغيير.
    now = DateTime(2027, 1, 2, 10, 0, 30);
    await tester.pump(const Duration(seconds: 30));
    expect(find.text(S.greetingMorning), findsWidgets,
        reason: 'الشاشة اتبنت من جديد في نفس الدقيقة');

    // الوقت بيعدّي والشاشة من غير إعادة بناء من برّه: لازم تقرا الساعة تاني.
    now = DateTime(2027, 1, 2, 20, 0);
    await tester.pump(const Duration(minutes: 1));

    expect(find.text(S.greetingMorning), findsNothing,
        reason: 'التحية لسه صباحية بعد ما الساعة بقت ٨ بالليل');
    expect(find.text(S.greetingEvening), findsWidgets);
  });
}
