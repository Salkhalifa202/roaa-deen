// فلاج الإطار: كان بيتمرّر على صفحة الصورة وهو مالوش أي أثر — الصورة
// بتحمل إطارها المطبوع، والشاشة بترجعها زي ما هي. يعني «بإطار» و«بدون إطار»
// كانوا بيقارنوا صورتين متطابقتين ويعدّوا، وده بيشهد على حاجة مش موجودة.
//
// الاختبار ده بيقيس اللي المستخدم بيشوفه: المساحة اللي النص بياخدها والزخرفة
// على الحواف. الفرق ٢٤ بكسل من كل جنب — مش فرق في الكود بس.

import 'package:deen/features/quran/mushaf_frame.dart';
import 'package:deen/features/quran/mushaf_ornament.dart';
import 'package:deen/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, {required bool showFrame}) async {
  tester.view.physicalSize = const Size(1080, 1200);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: MushafPageView(
          pageNumber: 12,
          showFrame: showFrame,
          child: const Padding(
            padding: EdgeInsets.all(8),
            child: Text('نص الصفحة'),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

double _textLeft(WidgetTester tester) =>
    tester.getTopLeft(find.text('نص الصفحة')).dx;

double _textRight(WidgetTester tester) =>
    tester.getTopRight(find.text('نص الصفحة')).dx;

void main() {
  testWidgets('الإطار بيغيّر المساحة اللي النص بياخدها',
      (WidgetTester tester) async {
    await _pump(tester, showFrame: true);
    final double withLeft = _textLeft(tester);
    final double withRight = _textRight(tester);
    final int withBorders = find
        .byWidgetPredicate((Widget w) =>
            w is CustomPaint && w.painter is MushafBorderPainter)
        .evaluate()
        .length;

    await _pump(tester, showFrame: false);
    final double withoutLeft = _textLeft(tester);
    final double withoutRight = _textRight(tester);
    final int withoutBorders = find
        .byWidgetPredicate((Widget w) =>
            w is CustomPaint && w.painter is MushafBorderPainter)
        .evaluate()
        .length;

    expect(withoutLeft, lessThan(withLeft),
        reason: 'بدون إطار النص لازم يبدأ أقرب للحافة');
    expect(withoutRight, greaterThan(withRight),
        reason: 'بدون إطار النص لازم يوصل أقرب للحافة');
    expect(withBorders, greaterThan(0), reason: 'الإطار مش مرسوم');
    expect(withoutBorders, 0, reason: 'الزخرفة لسه بتترسم مع إن الإطار مقفول');
  });

  test('تمرير showFrame: false مع صفحة صورة بيرفض', () {
    expect(
      () => MushafPageView(
        pageNumber: 1,
        bare: true,
        showFrame: false,
        child: const SizedBox.shrink(),
      ),
      throwsAssertionError,
      reason: 'صفحة الصورة بتحمل إطارها المطبوع: الفلاج مالوش معنى عليها',
    );
  });
}
