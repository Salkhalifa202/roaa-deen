// مفتاح ألوان التجويد: كل لون على الصفحة المطبوعة له سطر، وكل اسم إما من
// مصدر منشور أو من قياس على الصفحة نفسها — مش من التخمين. واللي بلا اسم
// بيتعرض بلا اسم.
import 'package:deen/features/quran/tajweed.dart';
import 'package:deen/features/quran/tajweed_colour_guide.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('قواعد التجويد السبعتاشر بألوان المفتاح المنشور', () {
    const Map<String, int> published = <String, int>{
      'ham_wasl': 0xFFAAAAAA,
      'laam_shamsiyah': 0xFFAAAAAA,
      'slnt': 0xFFAAAAAA,
      'ghunnah': 0xFFFF7E1E,
      'idgham_ghunnah': 0xFF169777,
      'idgham_wo_ghunnah': 0xFF169200,
      'idgham_shafawi': 0xFF58B800,
      'idgham_mutajanisayn': 0xFFA1A1A1,
      'idgham_mutaqaribayn': 0xFFA1A1A1,
      'ikhafa': 0xFF9400A8,
      'ikhafa_shafawi': 0xFFD500B7,
      'iqlab': 0xFF26BFFD,
      'qalaqah': 0xFFDD0008,
      'madda_normal': 0xFF537FFF,
      'madda_permissible': 0xFF4050FF,
      'madda_obligatory': 0xFF2144C1,
      'madda_necessary': 0xFF000EBC,
    };
    expect(tajweedRules.length, 17);
    for (final TajweedRule rule in tajweedRules) {
      expect(published.containsKey(rule.id), isTrue, reason: rule.id);
      expect(rule.color.toARGB32(), published[rule.id], reason: rule.id);
      expect(rule.labelAr.trim(), isNotEmpty, reason: rule.id);
    }
  });

  test('مفتاح الصفحة: ألوان لوحة خط V4، والمجهول بلا اسم', () {
    // لوحة CPAL (palette 0) في p001.ttf — نفس خط الصفحات.
    const Set<int> palette = <int>{
      0xFF000000, 0xFFA5A5A5, 0xFFA3A5A5, 0xFFB50000, 0xFFFF7B00,
      0xFFCE9E00, 0xFF09B000, 0xFF3F48E6, 0xFF2FADFF, 0xFFF40000,
      0xFF2CA4AB, 0xFFFF0080, 0xFFD8E9D8, 0xFF9FA5A5,
    };
    for (final TajweedLegendRow row in <TajweedLegendRow>[
      ...kTajweedLegend,
      ...kTajweedOrnamentRows,
    ]) {
      expect(palette.contains(row.colour.toARGB32()), isTrue,
          reason: 'لون مش من لوحة الصفحة: ${row.colour}');
    }
    // المدّات الأربعة بألوانها المقيسة.
    final Map<int, String?> byColour = <int, String?>{
      for (final TajweedLegendRow r in kTajweedLegend)
        r.colour.toARGB32(): r.rule,
    };
    expect(byColour[0xFFB50000], contains('لازم'));
    expect(byColour[0xFFFF7B00], contains('جائز'));
    expect(byColour[0xFFCE9E00], contains('طبيعي'));
    expect(byColour[0xFFF40000], contains('واجب'));
    expect(byColour[0xFF3F48E6], 'تفخيم');
    // لون واحد بس في المفتاح بلا اسم — وده اللي بنقوله لمين بيسأل.
    final int unnamed = kTajweedLegend.where((TajweedLegendRow r) => !r.named).length;
    expect(unnamed, 1);
  });

  testWidgets('المفتاح بيرسم كل سطر، والمجهول بيتعرض من غير اسم',
      (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (BuildContext context) => TextButton(
          onPressed: () => showTajweedColourGuide(context),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    for (final TajweedLegendRow row in kTajweedLegend) {
      if (row.named) {
        expect(find.text(row.rule!), findsOneWidget, reason: row.rule);
      }
    }
    expect(find.text('بلا اسم في المصادر'), findsOneWidget);
    expect(find.text('تفخيم'), findsOneWidget);
  });
}
