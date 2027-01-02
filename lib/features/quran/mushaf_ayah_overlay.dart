// تظليل الآية فوق صورة الصفحة.
//
// المصدر المرخّص بيدي **مضلّع (polygon) لكل آية**، مش مستطيل، لأن سطر
// المصحف ملتوي ومتداخل. فالطبقة دي بتستقبل `List<Offset>` لكل آية وترسم
// الشكل زي ما هو، وبتعرف كمان أي آية تحت الإصبع.
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// شكل آية واحدة على صفحة.
class MushafAyahShape {
  const MushafAyahShape({
    required this.ayah,
    required this.polygon,
    this.lines = const <Rect>[],
    this.surah,
  });

  /// رقم الآية في السورة.
  final int ayah;

  /// رقم السورة اللي الآية فيها.
  ///
  /// الصفحة اللي فيها أكتر من سورة (زي آخر صفحة) فيها آية ١ و٢ و٣ من كل
  /// سورة، فروقم الآية لوحده مش كفاية عشان تعرف تفتح أنهي واحدة.
  final int? surah;

  /// نفس الشكل بزيادة مستطيل سطر (الآية اللي على كذا سطر).
  MushafAyahShape withLine(Rect rect) => MushafAyahShape(
        ayah: ayah,
        surah: surah,
        polygon: polygon,
        lines: <Rect>[...lines, rect],
      );

  /// نقاط المضلّع، بنسب من ٠ لـ١ من عرض الصورة وارتفاعها.
  ///
  /// النسب مش بكسل، عشان نفس الشكل يشتغل على أي مقاس صفحة.
  final List<Offset> polygon;

  /// مستطيل لكل سطر من سطور الآية، بنسب ٠..١.
  ///
  /// الآية اللي على ٣ سطور مستطيلها الواحد بيطلع بلوك، فالمصدر بيدي
  /// مستطيل لكل سطر والتظليل بيترسم سطر سطر.
  final List<Rect> lines;

  /// من صيغة `shapes/pNNN.json`: قائمة آيات، وكل آية فيها `polygon` نص
  /// «x,y x,y ...» ببكسل الكانفس، و`lines` بكسل. كل الإحداثيات بتتحوّل
  /// لنسب ٠..١ بالكانفس.
  factory MushafAyahShape.fromPageJson(
    Map<String, dynamic> json, {
    required Size canvas,
  }) {
    final double w = canvas.width;
    final double h = canvas.height;
    final String poly = (json['polygon'] as String?) ?? '';
    final List<Offset> points = <Offset>[];
    for (final String pair in poly.split(' ')) {
      final List<String> xy = pair.split(',');
      if (xy.length != 2) continue;
      final double? x = double.tryParse(xy[0]);
      final double? y = double.tryParse(xy[1]);
      if (x == null || y == null) continue;
      points.add(Offset(x / w, y / h));
    }
    final List<Rect> lines = <Rect>[];
    for (final dynamic item
        in (json['lines'] as List<dynamic>?) ?? <dynamic>[]) {
      if (item is List && item.length >= 4) {
        lines.add(Rect.fromLTRB(
          (item[0] as num).toDouble() / w,
          (item[1] as num).toDouble() / h,
          (item[2] as num).toDouble() / w,
          (item[3] as num).toDouble() / h,
        ));
      }
    }
    return MushafAyahShape(
      ayah: (json['ayahNumber'] as num).toInt(),
      polygon: points,
      lines: lines,
    );
  }

  /// مستطيلات السطور من صيغة المصدر: `[[x0,y0,x1,y1], ...]`.
  static List<Rect> linesFromJson(List<dynamic>? raw) {
    if (raw == null) return const <Rect>[];
    return <Rect>[
      for (final dynamic item in raw)
        if (item is List && item.length >= 4)
          Rect.fromLTRB(
            (item[0] as num).toDouble(),
            (item[1] as num).toDouble(),
            (item[2] as num).toDouble(),
            (item[3] as num).toDouble(),
          ),
    ];
  }

  /// من صيغة المصدر: `{"ayah": 3, "polygon": [x0, y0, x1, y1, ...]}`.
  factory MushafAyahShape.fromJson(Map<String, dynamic> json) {
    final List<dynamic> raw = (json['polygon'] as List<dynamic>?) ?? <dynamic>[];
    final List<Offset> points = <Offset>[];
    for (int i = 0; i + 1 < raw.length; i += 2) {
      points.add(Offset(
        (raw[i] as num).toDouble(),
        (raw[i + 1] as num).toDouble(),
      ));
    }
    return MushafAyahShape(
      ayah: (json['ayah'] as num).toInt(),
      polygon: points,
      lines: linesFromJson(json['lines'] as List<dynamic>?),
    );
  }

  /// المضلّع بمقاس الرسم الفعلي.
  Path pathFor(Size size) {
    return Path()
      ..addPolygon(
        <Offset>[
          for (final Offset p in polygon)
            Offset(p.dx * size.width, p.dy * size.height),
        ],
        true,
      );
  }

  /// النقطة جوه الآية؟ المستطيلات الأول (المرسوم من النص)، وبعدها المضلّع
  /// (المرسوم من صورة الصفحة).
  bool contains(Offset normalized) {
    for (final Rect r in lines) {
      if (r.contains(normalized)) return true;
    }
    return polygon.length >= 3 && pointInPolygon(polygon, normalized);
  }
}

/// أشكال صفحة كاملة.
class MushafPageShapes {
  const MushafPageShapes({required this.page, required this.ayahs});

  final int page;
  final List<MushafAyahShape> ayahs;

  factory MushafPageShapes.fromJson(Map<String, dynamic> json) {
    final List<dynamic> raw = (json['ayahs'] as List<dynamic>?) ?? <dynamic>[];
    return MushafPageShapes(
      page: (json['page'] as num).toInt(),
      ayahs: <MushafAyahShape>[
        for (final dynamic item in raw)
          MushafAyahShape.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  /// من ملف `shapes/pNNN.json`: قائمة آيات بالبكسل على كانفس الصفحة.
  factory MushafPageShapes.fromPageList(
    List<dynamic> list, {
    required Size canvas,
    required int page,
  }) {
    return MushafPageShapes(
      page: page,
      ayahs: <MushafAyahShape>[
        for (final dynamic item in list)
          MushafAyahShape.fromPageJson(
            (item as Map).cast<String, dynamic>(),
            canvas: canvas,
          ),
      ],
    );
  }

  MushafAyahShape? shapeFor(int ayah) {
    for (final MushafAyahShape s in ayahs) {
      if (s.ayah == ayah) return s;
    }
    return null;
  }
}

/// النقطة جوّه المضلّع؟ (عدّ التقاطعات، بيشتغل مع أي شكل مقفول)
bool pointInPolygon(List<Offset> polygon, Offset point) {
  if (polygon.length < 3) return false;
  bool inside = false;
  int j = polygon.length - 1;
  for (int i = 0; i < polygon.length; i++) {
    final Offset a = polygon[i];
    final Offset b = polygon[j];
    final bool crosses = (a.dy > point.dy) != (b.dy > point.dy);
    if (crosses) {
      final double x = (b.dx - a.dx) * (point.dy - a.dy) / (b.dy - a.dy) + a.dx;
      if (point.dx < x) inside = !inside;
    }
    j = i;
  }
  return inside;
}

/// أي شكل تحت نقطة (بنسب ٠..١)؟
MushafAyahShape? shapeAtPoint(List<MushafAyahShape> shapes, Offset normalized) {
  for (final MushafAyahShape shape in shapes.reversed) {
    if (shape.contains(normalized)) return shape;
  }
  return null;
}

/// أي آية تحت نقطة (بنسب ٠..١)؟ آخر شكل بيغطي النقطة هو الأقرب للإصبع.
int? ayahAtPoint(List<MushafAyahShape> shapes, Offset normalized) {
  for (final MushafAyahShape shape in shapes.reversed) {
    if (shape.contains(normalized)) return shape.ayah;
  }
  return null;
}

/// طبقة شفافة فوق الصورة: بتلوّن الآية الجارية وبتقول أي آية اتلمست.
class MushafAyahOverlay extends StatelessWidget {
  const MushafAyahOverlay({
    super.key,
    required this.shapes,
    this.playing,
    this.color,
    this.onAyahTap,
    this.onAyahShapeTap,
    this.imageRect,
  });

  final List<MushafAyahShape> shapes;

  /// الآية اللي بتتلا دلوقتي.
  final int? playing;

  final Color? color;

  /// بيتنادى برقم الآية اللي تحت الإصبع، أو `null` لو الإصبع على فراغ.
  final ValueChanged<int?>? onAyahTap;

  /// زي [onAyahTap] بس بيدي الشكل كامل، عشان السورة تفضل معروفة على
  /// الصفحات اللي فيها أكتر من سورة.
  final ValueChanged<MushafAyahShape?>? onAyahShapeTap;

  /// مكان الصورة جوه الطبقة. المضلّعات بنسب من الصورة، فالتحويل ده بيحطها
  /// في مكانها بعد ما الصورة تتكبّر أو تتحرك.
  final Rect? imageRect;

  @override
  Widget build(BuildContext context) {
    final Color tint = color ??
        Theme.of(context).colorScheme.secondary.withValues(alpha: 0.22);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Size size = Size(constraints.maxWidth, constraints.maxHeight);
        final Rect area = imageRect ??
            Rect.fromLTWH(0, 0, size.width, size.height);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (onAyahTap == null && onAyahShapeTap == null)
              ? null
              : (TapUpDetails details) {
                  final Offset p = Offset(
                    area.width == 0
                        ? 0
                        : (details.localPosition.dx - area.left) / area.width,
                    area.height == 0
                        ? 0
                        : (details.localPosition.dy - area.top) / area.height,
                  );
                  final MushafAyahShape? hit = shapeAtPoint(shapes, p);
                  onAyahShapeTap?.call(hit);
                  onAyahTap?.call(hit?.ayah);
                },
          child: CustomPaint(
            size: size,
            painter: _OverlayPainter(
              shapes: shapes,
              playing: playing,
              tint: tint,
              area: area,
            ),
          ),
        );
      },
    );
  }
}

class _OverlayPainter extends CustomPainter {
  const _OverlayPainter({
    required this.shapes,
    required this.playing,
    required this.tint,
    required this.area,
  });

  final List<MushafAyahShape> shapes;
  final int? playing;
  final Color tint;
  final Rect area;

  @override
  void paint(Canvas canvas, Size size) {
    final int? current = playing;
    if (current == null) return;
    final Paint paint = Paint()
      ..style = PaintingStyle.fill
      ..color = tint;
    RRect round(Rect r) => RRect.fromRectAndRadius(
          r,
          Radius.circular(math.min(r.height, area.height * 0.02) * 0.6),
        );
    for (final MushafAyahShape shape in shapes) {
      if (shape.ayah != current) continue;
      if (shape.lines.isNotEmpty) {
        // سطر سطر: مستطيل مدوّر لكل سطر، مش بلوك واحد.
        for (final Rect line in shape.lines) {
          final Rect r = Rect.fromLTRB(
            area.left + line.left * area.width,
            area.top + line.top * area.height,
            area.left + line.right * area.width,
            area.top + line.bottom * area.height,
          );
          canvas.drawRRect(round(r), paint);
        }
        continue;
      }
      if (shape.polygon.length < 3) continue;
      canvas.drawPath(_pathIn(shape, area), paint);
    }
  }

  Path _pathIn(MushafAyahShape shape, Rect area) {
    return Path()
      ..addPolygon(
        <Offset>[
          for (final Offset p in shape.polygon)
            Offset(area.left + p.dx * area.width,
                area.top + p.dy * area.height),
        ],
        true,
      );
  }

  @override
  bool shouldRepaint(_OverlayPainter old) =>
      old.playing != playing ||
      old.tint != tint ||
      old.shapes != shapes ||
      old.area != area;
}
