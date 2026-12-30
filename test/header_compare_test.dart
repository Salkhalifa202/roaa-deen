import 'dart:io';

import 'package:deen/theme/app_theme.dart';
import 'package:deen/theme/royal_ornament.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// ورقة مقارنة خطوط عناوين الأقسام: نفس الخمس عناوين بثلاث خطوط،
/// بنفس اللون ونفس الزخرفة ونفس العلاقة بين المقاسات.
///
/// التشغيل:
///   flutter test --update-goldens test/header_compare_test.dart
const Size _physical = Size(2000, 1960);
const double _dpr = 2.75;

const List<String> _titles = <String>[
  'الأذكار',
  'أسماء الله الحسنى',
  'التقويم',
  'الأربعون النووية',
  'المناسبات',
];

class _HFont {
  const _HFont(this.letter, this.label, this.family, this.size, this.weight);
  final String letter;
  final String label;
  final String family;
  final double size;
  final FontWeight weight;
}

const List<_HFont> _fonts = <_HFont>[
  _HFont('أ', 'ReemKufi — الحالي', 'ReemKufi', 23, FontWeight.w600),
  _HFont('ب', 'Amiri — المعدّل', 'Amiri', 27, FontWeight.w700),
  _HFont('ج', 'Cairo Bold', 'Cairo', 23, FontWeight.w700),
];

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
  await load('ReemKufi', <String>[
    'assets/fonts/ReemKufi-Regular.ttf',
    'assets/fonts/ReemKufi-SemiBold.ttf',
  ]);
}

Widget _cell(_HFont f, String title) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        RoyalCartouche(
          title: title,
          fontFamily: f.family,
          fontSize: f.size,
          fontWeight: f.weight,
        ),
        const SizedBox(height: 6),
        const RoyalRule(height: 10),
      ],
    ),
  );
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

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadFonts();
  });

  testWidgets('ورقة مقارنة العناوين', (tester) async {
    tester.view.physicalSize = _physical;
    tester.view.devicePixelRatio = _dpr;
    addTearDown(tester.view.reset);

    final Widget sheet = MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      locale: const Locale('ar'),
      supportedLocales: const <Locale>[Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (BuildContext context, Widget? child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: Scaffold(
        body: RoyalPaper(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
          child: Column(
            children: <Widget>[
              // عناوين الأعمدة
              Row(
                children: <Widget>[
                  for (final _HFont f in _fonts)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Column(
                          children: <Widget>[
                            Text(
                              f.letter,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: RoyalPalette.goldDeep,
                              ),
                            ),
                            Text(
                              f.label,
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 11,
                                color: RoyalPalette.metaInk,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              const RoyalRule(height: 10),
              for (final String t in _titles)
                Expanded(
                  child: Row(
                    children: <Widget>[
                      for (final _HFont f in _fonts) Expanded(child: _cell(f, t)),
                    ],
                  ),
                ),
              Text(
                'أ: ReemKufi ٢٣ / ٦٠٠ — ب: Amiri ٢٧ / ٧٠٠ — ج: Cairo Bold ٢٣ / ٧٠٠ · نفس اللون ونفس الخرطوشة والفاصل',
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 10,
                  color: RoyalPalette.metaInk,
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );

    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _FileAssetBundle('build/unit_test_assets'),
        child: sheet,
      ),
    );
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/header_compare.png'),
    );
  });
}
