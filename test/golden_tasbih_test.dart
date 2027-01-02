import 'dart:io';

import 'package:deen/core/settings_controller.dart';
import 'package:deen/core/storage.dart';
import 'package:deen/core/tasbih_state.dart';
import 'package:deen/features/tasbih/dhikr_detail_screen.dart';
import 'package:deen/features/tasbih/dhikr_library_screen.dart';
import 'package:deen/features/tasbih/tasbih_calendar_screen.dart';
import 'package:deen/features/tasbih/tasbih_dhikr_library.dart';
import 'package:deen/features/tasbih/my_adhkar_screen.dart';
import 'package:deen/features/tasbih/tasbih_materials.dart';
import 'package:deen/features/tasbih/tasbih_my_adhkar.dart';
import 'package:deen/features/tasbih/tasbih_screen.dart';
import 'package:deen/features/tasbih/tasbih_stats.dart';
import 'package:deen/features/tasbih/tasbih_stats_screen.dart';
import 'package:deen/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// صور شاشات المسبحة وحدها، بمقاس موبايل حقيقي 1080×2400 عند 2.75x
/// (مساحة منطقية 393×873) — نفس مقاس باقي صور التطبيق.
///
/// التشغيل:
///   flutter test --update-goldens test/golden_tasbih_test.dart
/// الصور تتكتب في test/goldens/.
const Size _physical = Size(1080, 2400);
const double _dpr = 2.75;

/// وقت ثابت لكل الصور اللي فيها تاريخ أو إحصائيات.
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

/// الأصول بتتقرأ من القرص: تحميل الأصول عبر القناة الافتراضية مش متاح
/// جوه هارنس الاختبار.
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
  required Brightness brightness,
  required String name,
  Size size = _physical,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = _dpr;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    DefaultAssetBundle(
      bundle: _FileAssetBundle('build/unit_test_assets'),
      child: _app(home: screen, brightness: brightness),
    ),
  );
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));

  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

/// حارس الأرقام: أي نص للمستخدم فيه رقم لاتيني بيفشل الاختبار.
final RegExp _latinDigit = RegExp(r'[0-9]');

Future<void> _expectNoLatinDigits(
  WidgetTester tester, {
  required Widget screen,
  required String label,
}) async {
  tester.view.physicalSize = _physical;
  tester.view.devicePixelRatio = _dpr;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    DefaultAssetBundle(
      bundle: _FileAssetBundle('build/unit_test_assets'),
      child: _app(home: screen, brightness: Brightness.light),
    ),
  );
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));

  final List<String> offenders = <String>[];
  for (final Element element in find.byType(Text).evaluate()) {
    final Text widget = element.widget as Text;
    final String text = widget.data ?? widget.textSpan?.toPlainText() ?? '';
    if (_latinDigit.hasMatch(text)) offenders.add(text);
  }
  expect(offenders, isEmpty, reason: '$label: نصوص فيها أرقام لاتينية');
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
      'tasbih.dhikr': 'subhanallah',
      'tasbih.today': 214,
      'tasbih.todayKey': '2026-12-28',
      'tasbih.total': 3184,
      'tasbih.best': 9,
      'tasbih.history':
          '{"2026-12-16":33,"2026-12-17":66,"2026-12-18":33,"2026-12-20":99,'
              '"2026-12-21":33,"2026-12-22":40,"2026-12-23":33,"2026-12-25":99,'
              '"2026-12-26":66,"2026-12-27":132,"2026-12-28":214}',
    });
    await AppStorage.init();
    SettingsController.instance.load();
    TasbihState.load();
    TasbihStats.load(_fixedNow);
  });

  testWidgets('tasbih rounds', (WidgetTester tester) async {
    // العدّاد بعد الهدفين: لازم يبان «الجولات: ٢» تحت «من ٣٣».
    final int before = TasbihState.count.value;
    final int targetBefore = TasbihState.target.value;
    await TasbihState.setTarget(33);
    await TasbihState.setCount(70);
    // الحالة عامة (static): لازم ترجع زي ما كانت، وإلا الصور اللي بعدها
    // في نفس الملف بتترسم بعدد غلط.
    addTearDown(() async {
      await TasbihState.setCount(before);
      await TasbihState.setTarget(targetBefore);
    });
    await _render(
      tester,
      screen: TasbihScreen(now: _fixedNow),
      brightness: Brightness.light,
      name: 'tasbih_rounds',
    );
  });

  testWidgets('tasbih light', (WidgetTester tester) async {
    await _render(
      tester,
      screen: TasbihScreen(now: _fixedNow),
      brightness: Brightness.light,
      name: 'tasbih3d_light',
    );
  });

  testWidgets('tasbih dark', (WidgetTester tester) async {
    await _render(
      tester,
      screen: TasbihScreen(now: _fixedNow),
      brightness: Brightness.dark,
      name: 'tasbih3d_dark',
    );
  });

  testWidgets('tasbih library', (WidgetTester tester) async {
    await _render(
      tester,
      screen: const DhikrLibraryScreen(),
      brightness: Brightness.light,
      name: 'tasbih3d_library',
    );
  });

  testWidgets('tasbih library dark', (WidgetTester tester) async {
    await _render(
      tester,
      screen: const DhikrLibraryScreen(),
      brightness: Brightness.dark,
      name: 'tasbih3d_library_dark',
    );
  });

  testWidgets('tasbih dhikr detail', (WidgetTester tester) async {
    await _render(
      tester,
      screen: DhikrDetailScreen(
        dhikr: tasbihDhikrById('subhanallah-wabihamdih'),
      ),
      brightness: Brightness.light,
      name: 'tasbih3d_dhikr_detail',
    );
  });

  testWidgets('tasbih stats', (WidgetTester tester) async {
    await _render(
      tester,
      screen: TasbihStatsScreen(now: _fixedNow),
      brightness: Brightness.light,
      name: 'tasbih3d_stats',
    );
  });

  testWidgets('tasbih stats dark', (WidgetTester tester) async {
    await _render(
      tester,
      screen: TasbihStatsScreen(now: _fixedNow),
      brightness: Brightness.dark,
      name: 'tasbih3d_stats_dark',
    );
  });

  testWidgets('tasbih calendar light', (WidgetTester tester) async {
    await TasbihState.setMaterial(TasbihMaterial.royalOnyx);
    await _render(
      tester,
      screen: TasbihCalendarScreen(now: _fixedNow),
      brightness: Brightness.light,
      name: 'tasbih3d_calendar_light',
    );
  });

  testWidgets('tasbih calendar dark', (WidgetTester tester) async {
    await TasbihState.setMaterial(TasbihMaterial.royalOnyx);
    await _render(
      tester,
      screen: TasbihCalendarScreen(now: _fixedNow),
      brightness: Brightness.dark,
      name: 'tasbih3d_calendar_dark',
    );
  });

  // royalOnyx هو الافتراضي (نفس صورة tasbih3d_*)، فاختباره كان بيقارن
  // الافتراضي بنفسه. التلات خامات التانية هي اللي بتختبر إن الخامة بتوصل
  // للشاشة فعلًا.
  for (final TasbihMaterial material in TasbihMaterial.values
      .where((TasbihMaterial m) => m != TasbihMaterial.royalOnyx)) {
    for (final bool dark in <bool>[false, true]) {
      testWidgets('tasbih material ${material.id} ${dark ? 'dark' : 'light'}',
          (WidgetTester tester) async {
        await TasbihState.setMaterial(material);
        await _render(
          tester,
          screen: TasbihScreen(now: _fixedNow),
          brightness: dark ? Brightness.dark : Brightness.light,
          name: 'tasbih3d_material_${material.id}_${dark ? 'dark' : 'light'}',
        );
      });
    }
  }

  testWidgets('tasbih material sheet', (WidgetTester tester) async {
    // الورقة لوحدها بمقاسها، من غير مساحة فاضية حواليها.
    await _render(
      tester,
      size: const Size(1080, 1020),
      screen: Scaffold(
        body: Stack(
          children: <Widget>[
            const Positioned.fill(child: ColoredBox(color: Color(0xFFFAF7F1))),
            Align(
              alignment: Alignment.bottomCenter,
              // شريط التنقل السفلي في أندرويد: الورقة بتتزحح فوقه.
              child: MediaQuery(
                data: const MediaQueryData(
                  size: Size(393, 873),
                  devicePixelRatio: 2.75,
                  padding: EdgeInsets.only(bottom: 34),
                ),
                child: Material(
                color: const Color(0xFFFFFFFF),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
                  child: const MaterialSheet(
                    selected: TasbihMaterial.emerald,
                    dark: false,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      brightness: Brightness.light,
      name: 'tasbih3d_material_sheet',
    );
  });

  testWidgets('tasbih my adhkar', (WidgetTester tester) async {
    // القسم فاضي عن قصد: مفيش ذكر مزروع، ولا نص ديني مستعار للعرض.
    await MyAdhkarStore.save(<MyDhikr>[]);
    await _render(
      tester,
      screen: const MyAdhkarScreen(),
      brightness: Brightness.light,
      name: 'tasbih3d_my_adhkar',
    );
  });

  testWidgets('tasbih my adhkar card', (WidgetTester tester) async {
    // نص مثال واضح إنه مثال — مش قرآن ولا حديث ولا ذكر مأثور.
    await MyAdhkarStore.save(<MyDhikr>[
      const MyDhikr(
        id: 'sample',
        text: 'مثال: ذكرٌ شخصي تكتبه أنت هنا',
        count: 33,
      ),
    ]);
    await _render(
      tester,
      screen: const MyAdhkarScreen(),
      brightness: Brightness.light,
      name: 'tasbih3d_my_adhkar_card',
    );
  });

  testWidgets('tasbih reminder sheet', (WidgetTester tester) async {
    // القيمة مباشرة من غير قناة التنبيهات: الاختبار مش مربوط بأندرويد.
    TasbihState.reminder.value = '08:00';
    await _render(
      tester,
      size: const Size(1080, 500),
      screen: Scaffold(
        body: Stack(
          children: <Widget>[
            const Positioned.fill(child: ColoredBox(color: Color(0xFFFAF7F1))),
            Align(
              alignment: Alignment.bottomCenter,
              child: Material(
                color: const Color(0xFFFFFFFF),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
                child: const ReminderSheet(),
              ),
            ),
          ],
        ),
      ),
      brightness: Brightness.light,
      name: 'tasbih3d_reminder_sheet',
    );
  });

  group('حارس الأرقام العربية', () {
    testWidgets('المسبحة', (WidgetTester tester) async {
      await _expectNoLatinDigits(
        tester,
        label: 'المسبحة',
        screen: TasbihScreen(now: _fixedNow),
      );
    });

    testWidgets('مكتبة الأذكار', (WidgetTester tester) async {
      await _expectNoLatinDigits(
        tester,
        label: 'مكتبة الأذكار',
        screen: const DhikrLibraryScreen(),
      );
    });

    testWidgets('تفاصيل الذكر', (WidgetTester tester) async {
      await _expectNoLatinDigits(
        tester,
        label: 'تفاصيل الذكر',
        screen: DhikrDetailScreen(dhikr: tasbihLibrary.first),
      );
    });

    testWidgets('التقويم الشهري', (WidgetTester tester) async {
      await _expectNoLatinDigits(
        tester,
        label: 'التقويم الشهري',
        screen: TasbihCalendarScreen(now: _fixedNow),
      );
    });

    testWidgets('الإحصائيات', (WidgetTester tester) async {
      await _expectNoLatinDigits(
        tester,
        label: 'الإحصائيات',
        screen: TasbihStatsScreen(now: _fixedNow),
      );
    });
  });
}
