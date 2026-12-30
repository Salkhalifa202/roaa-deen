import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'tasbih_materials.dart';

/// رسم المسبحة شبه المجسمة بالكامل: حلقة من ٣٣ حبة على خيط، كل حبة كرة
/// بإضاءة من ناحية والمصباح، ولمعة وظل تلامس، مع هالة مصباح دافئة
/// وضوء قمر بارد على الأطراف — يعني صورة مرسومة بالكود، مش صورة جاهزة.
class MisbahaPainter extends CustomPainter {
  const MisbahaPainter({
    required this.lit,
    required this.beadCount,
    required this.material,
    required this.dark,
  });

  /// عدد الحبات اللي اتسبّح بيها في الدورة الحالية (٠ … [beadCount]).
  final int lit;

  /// عدد حبات العنقود الواحد.
  final int beadCount;

  /// خامة المسبحة: ألوان الحبات والخلفية.
  final TasbihMaterial material;

  final bool dark;

  static const double _topFactor = 0.085;
  static const double _bottomFactor = 0.945;
  static const double _widthFactor = 0.39;

  Offset _center(int index, Size size) {
    final double angle = -math.pi / 2 + 2 * math.pi * index / beadCount;
    final double cx = size.width / 2;
    final double topY = size.height * _topFactor;
    final double bottomY = size.height * _bottomFactor;
    final double cy = (topY + bottomY) / 2;
    final double ry = (bottomY - topY) / 2;
    final double rx = size.width * _widthFactor;
    // تضييق أعلى الحلقة شوية: العنقود المعلّق مش بيضاوي تمامًا.
    final double taper = 0.80 + 0.20 * ((math.sin(angle) + 1) / 2);
    return Offset(cx + rx * math.cos(angle) * taper, cy + ry * math.sin(angle));
  }

  double _radius(Size size) {
    final double rx = size.width * _widthFactor;
    final double ry = (size.height * (_bottomFactor - _topFactor)) / 2;
    // محيط بيضاوي (تقريب رامانوجان) ÷ عدد الحبات = المسافة بين كل حبتين.
    final double perimeter = math.pi *
        (3 * (rx + ry) - math.sqrt((3 * rx + ry) * (rx + 3 * ry)));
    return (perimeter / beadCount) * 0.52;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final MisbahaPalette palette = material.palette(dark: dark);
    final double baseRadius = _radius(size);
    _paintHanger(canvas, size, palette, baseRadius);
    _paintCord(canvas, size, palette, baseRadius);

    // الحبات اللي تحت بتترسم بعد اللي فوق، فاللي أقرب للعين يبان فوقها.
    final List<int> order = List<int>.generate(beadCount, (int i) => i)
      ..sort((int a, int b) =>
          _center(a, size).dy.compareTo(_center(b, size).dy));

    for (final int index in order) {
      final Offset center = _center(index, size);
      final double depth = (math.sin(
                  -math.pi / 2 + 2 * math.pi * index / beadCount) +
              1) /
          2;
      final double radius =
          baseRadius * (0.94 + 0.10 * depth) * (1 + 0.02 * math.sin(index * 2.1));
      final bool isLit = index < lit;
      final bool isNext = lit < beadCount && index == lit;
      // آخر حبة معدودة هي «الحالية»، واللي بعدها «الجاية» — الاتنين عليهم
      // حلقة، فالحد الفاصل بين المعدود والباقي يبقى واضح ومش حاد.
      final bool isLast = isLit && index == lit - 1;
      final BeadColors colors = isLit
          ? ((isLast || isNext) ? palette.lit.active() : palette.lit)
          : (isNext ? palette.unlit.active() : palette.unlit);
      _paintBead(
        canvas,
        center,
        radius,
        colors,
        ring: isNext || isLast,
        lit: isLit,
        goldRing: palette.goldRing,
      );
    }
  }

  @override
  bool shouldRepaint(MisbahaPainter oldDelegate) =>
      oldDelegate.lit != lit ||
      oldDelegate.beadCount != beadCount ||
      oldDelegate.dark != dark ||
      oldDelegate.material != material;
  void _paintHanger(Canvas canvas, Size size, MisbahaPalette palette, double r) {
    final Offset top = _center(0, size);
    // خيط رفيع بيطلع من الحلقة لبرّه الكادر وبخفت تدريجيًا: بيوحي إن
    // العنقود معلّق، من غير ما يبان زي مسمار.
    final Rect band = Rect.fromLTRB(
      top.dx - r * 0.18,
      -r,
      top.dx + r * 0.18,
      top.dy,
    );
    canvas.drawRect(
      band,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            palette.cord.withValues(alpha: 0),
            palette.cord.withValues(alpha: 0.55),
          ],
        ).createShader(band),
    );
  }

  void _paintCord(Canvas canvas, Size size, MisbahaPalette palette, double r) {
    final Path path = Path();
    for (int i = 0; i < beadCount; i++) {
      final Offset p = _center(i, size);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.52
        ..strokeJoin = StrokeJoin.round
        ..color = palette.cord,
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.14
        ..strokeJoin = StrokeJoin.round
        ..color = palette.cordHighlight,
    );
  }

  void _paintBead(
    Canvas canvas,
    Offset center,
    double radius,
    BeadColors bead, {
    bool ring = false,
    bool lit = false,
    Color? goldRing,
  }) {
    final Rect rect = Rect.fromCircle(center: center, radius: radius);

    if (bead.glow > 0) {
      canvas.drawCircle(
        center,
        radius * 2.0,
        Paint()
          ..color = bead.glowColor.withValues(alpha: bead.glow)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 1.15),
      );
    }

    // ظل التلامس: بيبعد الحبة عن الخلفية ويوحي إنها كرة مش دايرة.
    canvas.drawCircle(
      center.translate(radius * 0.10, radius * 0.22),
      radius * 0.97,
      Paint()
        ..color = bead.shadow.withValues(alpha: bead.shadowAlpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.55),
    );

    // جسم الكرة: إضاءة من فوق الشمال، وغروب في الحرف المقابل.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.40, -0.44),
          radius: 1.18,
          colors: <Color>[bead.highlight, bead.mid, bead.low],
          stops: const <double>[0.0, 0.34, 1.0],
        ).createShader(rect),
    );

    // ضوء القمر على الحرف السفلي اليمين.
    canvas.save();
    canvas.clipPath(Path()..addOval(rect));
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.62, 0.72),
          radius: 0.98,
          colors: <Color>[
            bead.rim.withValues(alpha: bead.rimAlpha),
            bead.rim.withValues(alpha: 0),
          ],
          stops: const <double>[0.28, 1.0],
        ).createShader(rect),
    );
    canvas.restore();

    // اللمعة.
    canvas.drawCircle(
      center.translate(-radius * 0.33, -radius * 0.40),
      radius * 0.17,
      Paint()
        ..color = Colors.white.withValues(alpha: bead.specular)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.07),
    );

    // حلقة ذهبية رفيعة على كل حبة معدودة: بتخلي العدّ يبان على أي خامة،
    // حتى «رخام أبيض» اللي لون حباته قريب من لون اللي بعدها.
    if (lit && goldRing != null) {
      canvas.drawCircle(
        center,
        radius * 0.90,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = radius * 0.10
          ..color = goldRing.withValues(alpha: ring ? 0.95 : 0.55),
      );
    }

    if (ring) {
      canvas.drawCircle(
        center,
        radius * 1.32,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = bead.glowColor.withValues(alpha: 0.85)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2),
      );
    }
  }
}

/// خلفية الليل: تدرّج داكن، وهالة مصباح دافئة، وضوء قمر بارد، وتعتيم أطراف.
/// بترسم على الشاشة كلها (مش على العنقود بس) عشان ما يبقاش فيه خط فاصل
/// بين شريط العنوان والخلفية.
class TasbihNightPainter extends CustomPainter {
  const TasbihNightPainter({required this.material, required this.dark});

  final TasbihMaterial material;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    _paintBackground(canvas, size, material.palette(dark: dark));
  }

  @override
  bool shouldRepaint(TasbihNightPainter oldDelegate) =>
      oldDelegate.dark != dark || oldDelegate.material != material;
}

void _paintBackground(Canvas canvas, Size size, MisbahaPalette palette) {
    final Rect rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[palette.bgTop, palette.bgBottom],
        ).createShader(rect),
    );

    // هالة المصباح: دافئة، من فوق الشمال.
    final Offset lamp = Offset(size.width * 0.30, size.height * 0.26);
    final double lampRadius = size.width * 1.05;
    canvas.drawCircle(
      lamp,
      lampRadius,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            palette.warm.withValues(alpha: palette.warmAlpha),
            palette.warm.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: lamp, radius: lampRadius)),
    );

    // ضوء القمر: بارد، من تحت اليمين — بيدي إحساس الليل على الحرف.
    final Offset moon = Offset(size.width * 0.94, size.height * 0.90);
    final double moonRadius = size.width * 0.85;
    canvas.drawCircle(
      moon,
      moonRadius,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            palette.cool.withValues(alpha: palette.coolAlpha),
            palette.cool.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: moon, radius: moonRadius)),
    );

    // تعتيم الأطراف: بيركّز العين على العنقود.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, 0.06),
          radius: 0.92,
          colors: <Color>[
            palette.vignette.withValues(alpha: 0),
            palette.vignette.withValues(alpha: palette.vignetteAlpha),
          ],
          stops: const <double>[0.5, 1.0],
        ).createShader(rect),
    );
  }
