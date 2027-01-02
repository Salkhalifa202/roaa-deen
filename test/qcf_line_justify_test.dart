// السطر المبرَّر: النص المشفّر مالوش مسافات، فالمسافة بين الكلمات جوه تقدم
// الحرف. لو التقدم أضيق من الطبع، الكلمات تلزق. الاختبار ده بيقيس اللي
// المستخدم بيشوفه: عرض السطر على قياس الطبع، ومسافة مرئية بين كل حرفين.

import 'dart:io';
import 'dart:convert';

import 'package:deen/features/quran/qcf_line.dart';
import 'package:deen/features/quran/qcf_font_preload.dart';
import 'package:deen/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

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

void main() {
  testWidgets('السطر بيملأ القياس وبين حروفه مسافة', (WidgetTester tester) async {
    QcfFonts.resetForTest();
    await QcfFonts.ensureWithBundle(1, _FileBundle('build/unit_test_assets'));
    final Map<String, dynamic> data = jsonDecode(utf8.decode(
        File('assets/quran/qcf/p001.json').readAsBytesSync())) as Map<String, dynamic>;
    final List<String> keys = data.keys.toList()
      ..sort((String a, String b) => int.parse(a).compareTo(int.parse(b)));
    final String line = data[keys.first] as String;

    const double measure = 830;
    const TextStyle style = TextStyle(
      fontFamily: 'QCF1',
      fontSize: 62,
      height: 1.0,
      color: Color(0xFF111111),
      decoration: TextDecoration.none,
    );

    final List<(double, double)> boxes = QcfJustifiedLine.slots(line, style, measure);
    expect(boxes.length, line.runes.length);
    // البسملة سطر قصير: الطبع بيتوسّطه بعرضه، مش بيتمدّد على القياس.
    final List<double> adv = QcfJustifiedLine.advances(line, style);
    final double natural = adv.reduce((double a, double b) => a + b);
    expect(natural, lessThan(measure * 0.85), reason: 'البسملة مش سطر قصير؟');
    expect(boxes.first.$1 + boxes.first.$2, closeTo(natural, 1.0),
        reason: 'السطر القصير لازم يبدأ من عرضه الطبيعي');
    // المسافة المرئية بين الكلمات جوه تقدم الحرف نفسه (صندوق الحرف أوسع من
    // حبره)، فبتتقاس من الصورة المرجعية مش من الصناديق: الصورة دي بتتحفظ
    // qcf_line_justified.png وفيها فواصل واضحة بين الكلمات.

    tester.view.physicalSize = const Size(1080, 400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: SizedBox(
            width: measure,
            child: QcfJustifiedLine(text: line, style: style, measure: measure),
          ),
        ),
      ),
    ));
    await tester.pump();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/qcf_line_justified.png'));
  });
}
