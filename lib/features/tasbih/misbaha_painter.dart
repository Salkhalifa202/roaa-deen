import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/brand.dart';

/// رسم المسبحة شبه المجسمة بالكامل: حلقة من ٣٣ حبة على خيط، كل حبة كرة
/// بإضاءة من ناحية والمصباح، ولمعة وظل تلامس، مع هالة مصباح دافئة
/// وضوء قمر بارد على الأطراف — يعني صورة مرسومة بالكود، مش صورة جاهزة.
class MisbahaPainter extends CustomPainter {
  const MisbahaPainter({
    required this.lit,
    required this.beadCount,
    required this.dark,
  });

  /// عدد الحبات اللي اتسبّح بيها في الدورة الحالية (٠ … [beadCount]).
  final int lit;

  /// عدد حبات العنقود الواحد.
  final int beadCount;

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
    final _Palette palette = dark ? const _Palette.dark() : const _Palette.light();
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
      _paintBead(
        canvas,
        center,
        radius,
        palette.bead(isLit: isLit, active: isNext),
        ring: isNext,
      );
    }
  }

  @override
  bool shouldRepaint(MisbahaPainter oldDelegate) =>
      oldDelegate.lit != lit ||
      oldDelegate.beadCount != beadCount ||
      oldDelegate.dark != dark;
  void _paintHanger(Canvas canvas, Size size, _Palette palette, double r) {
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

  void _paintCord(Canvas canvas, Size size, _Palette palette, double r) {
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
    _Bead bead, {
    bool ring = false,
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
  const TasbihNightPainter({required this.dark});

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    _paintBackground(
      canvas,
      size,
      dark ? const _Palette.dark() : const _Palette.light(),
    );
  }

  @override
  bool shouldRepaint(TasbihNightPainter oldDelegate) => oldDelegate.dark != dark;
}

void _paintBackground(Canvas canvas, Size size, _Palette palette) {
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

/// حبة واحدة: ألوانها وإضاءتها.
class _Bead {
  const _Bead({
    required this.highlight,
    required this.mid,
    required this.low,
    required this.rim,
    required this.rimAlpha,
    required this.specular,
    required this.shadow,
    required this.shadowAlpha,
    required this.glow,
    required this.glowColor,
  });

  final Color highlight;
  final Color mid;
  final Color low;
  final Color rim;
  final double rimAlpha;
  final double specular;
  final Color shadow;
  final double shadowAlpha;
  final double glow;
  final Color glowColor;
}

class _Palette {
  const _Palette.dark()
      : bgTop = const Color(0xFF0A0A0B),
        bgBottom = const Color(0xFF14110A),
        warm = Brand.gold,
        warmAlpha = 0.26,
        cool = const Color(0xFF5B8FD6),
        coolAlpha = 0.13,
        vignette = const Color(0xFF000000),
        vignetteAlpha = 0.42,
        cord = const Color(0xFF1B1B1F),
        cordHighlight = const Color(0x22FFFFFF);

  const _Palette.light()
      : bgTop = const Color(0xFFFBF8F2),
        bgBottom = const Color(0xFFEDE4D2),
        warm = Brand.gold,
        warmAlpha = 0.26,
        cool = const Color(0xFF7FA8D9),
        coolAlpha = 0.10,
        vignette = const Color(0xFF6B5B33),
        vignetteAlpha = 0.16,
        cord = const Color(0xFFD8CDB6),
        cordHighlight = const Color(0x66FFFFFF);

  final Color bgTop;
  final Color bgBottom;
  final Color warm;
  final double warmAlpha;
  final Color cool;
  final double coolAlpha;
  final Color vignette;
  final double vignetteAlpha;
  final Color cord;
  final Color cordHighlight;

  bool get _isDark => vignetteAlpha > 0.3;

  _Bead bead({required bool isLit, required bool active}) {
    if (_isDark) {
      if (isLit) {
        return _Bead(
          highlight: const Color(0xFFFFEDB4),
          mid: const Color(0xFFD3A63A),
          low: const Color(0xFF4A3403),
          rim: const Color(0xFF9CC4FF),
          rimAlpha: 0.30,
          specular: 0.90,
          shadow: const Color(0xFF000000),
          shadowAlpha: 0.55,
          glow: active ? 0.22 : 0.10,
          glowColor: Brand.goldBright,
        );
      }
      return _Bead(
        highlight: active ? const Color(0xFF4C4A42) : const Color(0xFF3A3A42),
        mid: const Color(0xFF26262C),
        low: const Color(0xFF0C0C0F),
        rim: Brand.goldBright,
        rimAlpha: active ? 0.34 : 0.16,
        specular: active ? 0.45 : 0.22,
        shadow: const Color(0xFF000000),
        shadowAlpha: 0.50,
        glow: active ? 0.14 : 0,
        glowColor: Brand.goldBright,
      );
    }
    if (isLit) {
      return _Bead(
        highlight: const Color(0xFFFFF8E2),
        mid: const Color(0xFFC9A227),
        low: const Color(0xFF6B4E06),
        rim: const Color(0xFF8FB6E8),
        rimAlpha: 0.22,
        specular: 0.95,
        shadow: const Color(0xFF6B5A2E),
        shadowAlpha: 0.26,
        glow: active ? 0.18 : 0.07,
        glowColor: Brand.gold,
      );
    }
    return _Bead(
      highlight: const Color(0xFFFFFFFF),
      mid: const Color(0xFFE7DFCE),
      low: const Color(0xFFB6AB92),
      rim: Brand.goldDeep,
      rimAlpha: active ? 0.30 : 0.14,
      specular: 0.70,
      shadow: const Color(0xFF6B5A2E),
      shadowAlpha: 0.22,
      glow: active ? 0.10 : 0,
      glowColor: Brand.gold,
    );
  }
}
