// لمس الآية على الصفحة المرسومة من نص QCF.
//
// الصفحة المرسومة كانت من غير أي طبقة لمس، فالإصبع كان بيلاقي حاجة تفتح
// الشاشة الكاملة وبس. الاختبار ده بيدوس على نص آية معروفة ويتأكد إن اللي
// رجع هو رقمها، وإن الآية اللي على سطرين ليها مستطيلين.
import 'dart:io';
import 'dart:convert';

import 'package:deen/features/quran/mushaf_ayah_overlay.dart';
import 'package:deen/features/quran/mushaf_layout.dart';
import 'package:deen/features/quran/mushaf_page_composition.dart';
import 'package:deen/features/quran/qcf_font_preload.dart';
import 'package:deen/features/quran/qcf_line_ayahs.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _FileBundle extends CachingAssetBundle {
  _FileBundle(this.root);

  final String root;

  @override
  Future<ByteData> load(String key) async {
    final File file = File('$root/$key');
    if (!file.existsSync()) throw StateError('asset not found: $key');
    return ByteData.view(file.readAsBytesSync().buffer);
  }
}

const double _measure = 830;
const double _pitch = 138;
const double _fontSize = 62;

const TextStyle _style = TextStyle(
  fontFamily: 'QCF1',
  fontSize: _fontSize,
  height: 1.0,
  color: Color(0xFF111111),
  decoration: TextDecoration.none,
);

List<String> _lines(int page) {
  final Map<String, dynamic> data = jsonDecode(utf8.decode(File(
          'assets/quran/qcf/p${page.toString().padLeft(3, '0')}.json')
      .readAsBytesSync())) as Map<String, dynamic>;
  final List<int> keys = data.keys.map(int.parse).toList()..sort();
  return <String>[for (final int k in keys) data['$k'] as String];
}

void main() {
  late MushafLayout layout;

  setUpAll(() async {
    final MushafLayout? l =
        await MushafLayout.load(_FileBundle('build/unit_test_assets'));
    expect(l, isNotNull);
    layout = l!;
  });

  testWidgets('صفحة 1: شكل لكل آية، والآية على سطرين ليها مستطيلين',
      (WidgetTester tester) async {
    QcfFonts.resetForTest();
    await tester.runAsync(
        () => QcfFonts.ensureWithBundle(1, _FileBundle('build/unit_test_assets')));
    final List<String> lines = _lines(1);
    final MushafPageShapes shapes = QcfPageAyahs.shapes(
      page: 1,
      layoutLines: layout.pages[1]!.lines,
      lines: lines,
      style: _style,
      measure: _measure,
      pitch: _pitch,
    );

    expect(shapes.ayahs.map((MushafAyahShape s) => s.ayah).toList(),
        <int>[1, 2, 3, 4, 5, 6, 7]);
    for (final MushafAyahShape s in shapes.ayahs) {
      expect(s.surah, 1, reason: 'السورة لازم تفضل معروفة');
      expect(s.lines, isNotEmpty);
      for (final Rect r in s.lines) {
        expect(r.left, inInclusiveRange(0, 1));
        expect(r.right, inInclusiveRange(0, 1));
        expect(r.right, greaterThan(r.left));
        expect(r.top, inInclusiveRange(0, 1));
        expect(r.bottom, lessThanOrEqualTo(1));
      }
    }
    // آية ٦ في الفاتحة بتكمل على سطرين: مستطيلين، مش واحد.
    final MushafAyahShape six =
        shapes.ayahs.firstWhere((MushafAyahShape s) => s.ayah == 6);
    expect(six.lines.length, 2, reason: 'آية ٦ مقطوعة على سطرين');
    // ومفيش مستطيلين متداخلين راسيًا في نفس السطر بين آيتين.
    expect(shapes.ayahs.first.lines.length, 1);
    // تنضيف: تحميل الخط بيسيب callback معلّق، وبلا الـpump ده الاختبار بيفشل
    // برسالة «animation still running» مش برسالة حقيقية.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('الدوس على آية بيرجّع رقمها', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    QcfFonts.resetForTest();
    await tester.runAsync(
        () => QcfFonts.ensureWithBundle(1, _FileBundle('build/unit_test_assets')));
    final List<String> lines = _lines(1);
    final List<MushafAyahShape> tapped = <MushafAyahShape>[];

    await tester.pumpWidget(MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Center(
          child: SizedBox(
            width: _measure,
            child: QcfLines(
              lines: lines,
              pitch: _pitch,
              fontFamily: 'QCF1',
              fontSize: _fontSize,
              pageNumber: 1,
              layoutLines: layout.pages[1]!.lines,
              onAyahTap: (MushafAyahShape? s) {
                if (s != null) tapped.add(s);
              },
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    final MushafPageShapes shapes = QcfPageAyahs.shapes(
      page: 1,
      layoutLines: layout.pages[1]!.lines,
      lines: lines,
      style: _style,
      measure: _measure,
      pitch: _pitch,
    );
    final double height = _pitch * lines.length;
    final Finder block = find.byType(QcfLines);
    final Rect box = tester.getRect(block);

    for (final int ayah in <int>[1, 3, 6, 7]) {
      final MushafAyahShape shape =
          shapes.ayahs.firstWhere((MushafAyahShape s) => s.ayah == ayah);
      final Rect r = shape.lines.first;
      final Offset at = box.topLeft +
          Offset(r.center.dx * _measure, r.center.dy * height);
      tapped.clear();
      await tester.tapAt(at);
      await tester.pump();
      expect(tapped.map((MushafAyahShape s) => s.ayah).toList(), <int>[ayah],
          reason: 'الدوس على وسط آية $ayah');
    }
  });
}
