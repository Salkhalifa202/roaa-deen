import 'dart:io';

import 'package:deen/features/settings/about_screen.dart';
import 'package:deen/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// صور نافذة «عن التطبيق» بمقاس موبايل حقيقي: ١٠٨٠×٢٤٠٠ عند 2.75x، نفس
/// مقاس باقي صور الشاشات.
///
/// التشغيل:
///   flutter test --update-goldens test/about_sheet_golden_test.dart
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
  await load('ReemKufi', <String>[
    'assets/fonts/ReemKufi-Regular.ttf',
    'assets/fonts/ReemKufi-SemiBold.ttf',
  ]);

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

class _FileAssetBundle extends CachingAssetBundle {
  _FileAssetBundle(this.root);

  final String root;

  @override
  Future<ByteData> load(String key) async {
    final file = File('$root/$key');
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

/// النافذة فوق حجابها. الخلفية ورا الحجاب مش شاشة التطبيق الحقيقية في
/// الاختبار ده — الغرض منه شكل الكارت وحجابه، لا الصفحة اللي تحته.
Future<void> _render(
  WidgetTester tester, {
  required Brightness brightness,
  required String name,
  bool toCredits = false,
}) async {
  tester.view.physicalSize = _physical;
  tester.view.devicePixelRatio = _dpr;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    DefaultAssetBundle(
      bundle: _FileAssetBundle('build/unit_test_assets'),
      child: _app(
        home: const ColoredBox(
          color: kAboutScrim,
          child: AboutCard(),
        ),
        brightness: brightness,
      ),
    ),
  );

  // صورة العلامة ورقم الإصدار بيتحمّلوا في زمن حقيقي مش ساعة وهمية.
  for (int i = 0; i < 3; i++) {
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 250));
    });
    await tester.pump();
  }
  await tester.pump(const Duration(milliseconds: 200));

  if (toCredits) {
    await tester.drag(find.byType(ListView), const Offset(0, -620));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  }

  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

void main() {
  testWidgets('about sheet light', (tester) async {
    await _loadFonts();
    await _render(tester, brightness: Brightness.light, name: 'about_sheet');
  });

  testWidgets('about sheet dark', (tester) async {
    await _loadFonts();
    await _render(tester, brightness: Brightness.dark, name: 'about_sheet_dark');
  });

  testWidgets('about sheet credits light', (tester) async {
    await _loadFonts();
    await _render(
      tester,
      brightness: Brightness.light,
      name: 'about_sheet_credits',
      toCredits: true,
    );
  });

  testWidgets('about sheet credits dark', (tester) async {
    await _loadFonts();
    await _render(
      tester,
      brightness: Brightness.dark,
      name: 'about_sheet_credits_dark',
      toCredits: true,
    );
  });
}
