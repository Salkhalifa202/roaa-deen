import 'package:deen/features/quran/mushaf_ayah_overlay.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // مربّع من (٠٫١, ٠٫١) لـ(٠٫٤, ٠٫٢) — سطر مصحف تقريبي.
  const List<Offset> box = <Offset>[
    Offset(0.1, 0.1),
    Offset(0.4, 0.1),
    Offset(0.4, 0.2),
    Offset(0.1, 0.2),
  ];

  test('النقطة جوّه المضلّع وبرّه', () {
    expect(pointInPolygon(box, const Offset(0.2, 0.15)), isTrue);
    expect(pointInPolygon(box, const Offset(0.5, 0.15)), isFalse);
    expect(pointInPolygon(box, const Offset(0.2, 0.25)), isFalse);
  });

  test('مضلّع ملتوي (زي سطر المصحف) بيتحسب صح', () {
    // شكل سداسي مايل، مش مستطيل.
    const List<Offset> slanted = <Offset>[
      Offset(0.10, 0.10),
      Offset(0.50, 0.14),
      Offset(0.52, 0.20),
      Offset(0.12, 0.18),
    ];
    expect(pointInPolygon(slanted, const Offset(0.30, 0.15)), isTrue);
    // جوّه المستطيل المحيط بس برّه المضلّع — ده الفرق عن التظليل المستطيل.
    expect(pointInPolygon(slanted, const Offset(0.51, 0.11)), isFalse);
  });

  test('أقل من ٣ نقاط مش شكل', () {
    expect(pointInPolygon(const <Offset>[], Offset.zero), isFalse);
    expect(
      pointInPolygon(const <Offset>[Offset(0, 0), Offset(1, 1)], Offset.zero),
      isFalse,
    );
  });

  test('أي آية تحت النقطة', () {
    final List<MushafAyahShape> shapes = <MushafAyahShape>[
      const MushafAyahShape(ayah: 1, polygon: box),
      const MushafAyahShape(
        ayah: 2,
        polygon: <Offset>[
          Offset(0.1, 0.3),
          Offset(0.6, 0.3),
          Offset(0.6, 0.4),
          Offset(0.1, 0.4),
        ],
      ),
    ];
    expect(ayahAtPoint(shapes, const Offset(0.2, 0.35)), 2);
    expect(ayahAtPoint(shapes, const Offset(0.2, 0.15)), 1);
    expect(ayahAtPoint(shapes, const Offset(0.9, 0.9)), isNull);
  });

  test('من صيغة المصدر: أزواج x,y متسلسلة', () {
    final MushafPageShapes page = MushafPageShapes.fromJson(
      <String, dynamic>{
        'page': 350,
        'ayahs': <dynamic>[
          <String, dynamic>{
            'ayah': 3,
            'polygon': <dynamic>[0.1, 0.1, 0.4, 0.1, 0.4, 0.2, 0.1, 0.2],
          },
        ],
      },
    );
    expect(page.page, 350);
    expect(page.ayahs.length, 1);
    expect(page.ayahs.first.ayah, 3);
    expect(page.ayahs.first.polygon.length, 4);
    expect(page.shapeFor(3)?.contains(const Offset(0.2, 0.15)), isTrue);
    expect(page.shapeFor(4), isNull);
  });

  test('مستطيل لكل سطر من صيغة المصدر', () {
    final MushafAyahShape shape = MushafAyahShape.fromJson(<String, dynamic>{
      'ayah': 109,
      'polygon': <dynamic>[0.1, 0.1, 0.9, 0.1, 0.9, 0.4, 0.1, 0.4],
      'lines': <dynamic>[
        <dynamic>[0.1, 0.10, 0.9, 0.15],
        <dynamic>[0.1, 0.20, 0.9, 0.25],
        <dynamic>[0.1, 0.30, 0.9, 0.35],
      ],
    });
    expect(shape.lines.length, 3);
    expect(shape.lines[1].top, 0.20);
    expect(shape.lines[2].bottom, 0.35);
  });

  test('صيغة shapes/pNNN.json بتتحوّل لنسب صح', () {
    // أول آية في صفحة ٣٥٠ زي ما هي في الملف: بكسل على كانفس ١٥٣٠×٢١٨٨.
    final Map<String, dynamic> raw = <String, dynamic>{
      'surahNumber': 24,
      'ayahNumber': 1,
      'polygon': '1366.32,492.88 1366.32,610.39 345.44,610.39 345.44,492.88',
      'bbox': <double>[345.44, 492.88, 1366.32, 610.39],
      'lines': <dynamic>[
        <dynamic>[417, 515, 1348, 617],
      ],
    };
    final MushafAyahShape shape = MushafAyahShape.fromPageJson(
      raw,
      canvas: const Size(1530, 2188),
    );
    expect(shape.ayah, 1);
    expect(shape.polygon.length, 4);
    expect(shape.lines.length, 1);
    // ٣٤٥٫٤٤ ÷ ١٥٣٠ = ٠٫٢٢٦، و٤٩٢٫٨٨ ÷ ٢١٨٨ = ٠٫٢٢٥
    expect(shape.polygon.last.dx, closeTo(0.2258, 0.001));
    expect(shape.polygon.last.dy, closeTo(0.2253, 0.001));
    expect(shape.lines.first.left, closeTo(0.2725, 0.001));
    expect(shape.lines.first.bottom, closeTo(0.2820, 0.001));
  });

  testWidgets('الطبقة بتترسم وبتقول أي آية اتلمست', (tester) async {
    int? tapped;
    final List<MushafAyahShape> shapes = <MushafAyahShape>[
      const MushafAyahShape(ayah: 7, polygon: box),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 400,
            child: Stack(
              children: <Widget>[
                Container(color: const Color(0xFFF7F1E1)),
                MushafAyahOverlay(
                  shapes: shapes,
                  playing: 7,
                  onAyahTap: (int? ayah) => tapped = ayah,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    // نقطة جوّه المضلّع (٠٫٢، ٠٫١٥) على مربّع ٤٠٠ = (٨٠، ٦٠).
    await tester.tapAt(const Offset(80, 60));
    await tester.pump();
    expect(tapped, 7);

    // نقطة برّه الشكل.
    await tester.tapAt(const Offset(360, 360));
    await tester.pump();
    expect(tapped, isNull);
  });
}
