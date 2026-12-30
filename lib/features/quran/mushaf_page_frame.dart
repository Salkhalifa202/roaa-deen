// برواز الصفحة الملكي، وأوضاع الصفحة التلاتة.
//
// الصفحة صورة مطبوعة معتمة من أصل مجمع الملك فهد، وورقها أخضر. فالبرواز
// بيتحط **حوالين** الصورة، والأوضاع بتتعمل بمعالجة لونية وقت العرض
// (مصفوفة ألوان) — مفيش طقم صور تاني.
//
// كل الزخرفة من primitives `lib/theme/royal_ornament.dart` (ملك وكيل تاني،
// مقروء ومش متعدّل هنا).
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/royal_ornament.dart';

/// أوضاع الصفحة: ورق أبيض، ورق كريمي، أو ليلي.
enum MushafTone { white, cream, night }

/// تحويل الألوان من ورق المصدر الأخضر لورق الوضع المختار.
///
/// المصفوفة خطية: كل قناة بتتحوّل بـ`a*c + b`. بنحلّها من نقطتين: ورق
/// المصدر بيروح للورق المطلوب، والحبر الغامق بيروح للحبر المطلوب. النتيجة
/// إن الصفحة كلها بتتقلب في الليلي: الورق غامق والنص فاتح، من غير طقم صور
/// تاني ومن غير ما نفقد الشكل.
class MushafToneMatrix {
  const MushafToneMatrix._();

  /// ورق أصل مجمع الملك فهد في الصور النضيفة.
  static const Color sourcePaper = Color(0xFFBFE8C1);

  /// الحبر الغامق التقريبي في نفس الصور.
  static const Color sourceInk = Color(0xFF1E1E1E);

  /// ورق الوضع وحبره.
  static (Color, Color) target(MushafTone tone) => switch (tone) {
        MushafTone.white => (const Color(0xFFFFFFFF), const Color(0xFF1B1B1B)),
        MushafTone.cream => (const Color(0xFFF7F1E1), const Color(0xFF1B1B1B)),
        MushafTone.night => (const Color(0xFF121614), const Color(0xFFE8ECE6)),
      };

  /// المصفوفة اللي بتحوّل ورق المصدر لورق الوضع.
  static List<double> matrixFor(
    MushafTone tone, {
    Color from = sourcePaper,
    Color ink = sourceInk,
  }) {
    final (Color to, Color toInk) = target(tone);
    // ColorFilter.matrix بيشتغل على قيم ٠..٢٥٥، مش ٠..١.
    final List<double> src = <double>[from.r * 255, from.g * 255, from.b * 255];
    final List<double> dst = <double>[to.r * 255, to.g * 255, to.b * 255];
    final List<double> srcInk = <double>[ink.r * 255, ink.g * 255, ink.b * 255];
    final List<double> dstInk = <double>[
      toInk.r * 255,
      toInk.g * 255,
      toInk.b * 255,
    ];
    final List<double> out = <double>[];
    for (int i = 0; i < 3; i++) {
      final double span = src[i] - srcInk[i];
      final double a = span.abs() < 1e-6 ? 1.0 : (dst[i] - dstInk[i]) / span;
      final double b = dstInk[i] - a * srcInk[i];
      out.addAll(<double>[a, 0, 0, 0, b]);
    }
    out.addAll(<double>[0, 0, 0, 1, 0]);
    return out;
  }

  static ColorFilter filterFor(MushafTone tone) =>
      ColorFilter.matrix(matrixFor(tone));

  /// تطبيق المصفوفة على لون — للاختبار، نفس حساب المتريكس.
  static Color mapColor(List<double> m, Color c) {
    double ch(int row) {
      final int i = row * 5;
      final double v = m[i] * (c.r * 255) +
          m[i + 1] * (c.g * 255) +
          m[i + 2] * (c.b * 255) +
          m[i + 3] * (c.a * 255) +
          m[i + 4];
      final double clamped = v < 0 ? 0 : (v > 255 ? 255 : v);
      return clamped / 255;
    }

    return Color.from(alpha: c.a, red: ch(0), green: ch(1), blue: ch(2));
  }

  /// ورق الشاشة حوالين الصفحة.
  static Color paperFor(MushafTone tone) => switch (tone) {
        MushafTone.white => const Color(0xFFFFFFFF),
        MushafTone.cream => RoyalPalette.paper,
        MushafTone.night => const Color(0xFF12100E),
      };

  static Brightness brightnessFor(MushafTone tone) =>
      tone == MushafTone.night ? Brightness.dark : Brightness.light;

  /// لون الحبر في كل وضع. الصفحة حبر أسود على شفاف، فبنلوّنها بالفلتر ده.
  static Color inkFor(MushafTone tone) => switch (tone) {
        MushafTone.white => const Color(0xFF141414),
        MushafTone.cream => const Color(0xFF3B2A16),
        MushafTone.night => const Color(0xFFF5EFE2),
      };

  /// لون التظليل في كل وضع: ذهبي شفاف ناعم في النهاري، عنبري دافي في الليلي.
  static Color highlightFor(MushafTone tone) => tone == MushafTone.night
      ? const Color(0x33E8B75C)
      : const Color(0x2EC9A227);

  /// فلتر الحبر: `srcIn` بيحافظ على شكل الحرف ونعومة الحواف بالظبط، لأن
  /// الشفافية بتفضل شفافية واللون بس بيتغيّر.
  static ColorFilter inkFilter(MushafTone tone) =>
      ColorFilter.mode(inkFor(tone), BlendMode.srcIn);
}

/// البرواز الملكي حوالين صورة الصفحة: شريط زمردي، خطّان ذهبيان، وأركان
/// مزدوجة الخط — هندسي، مش زخرفة متكرّرة على الطول.
class MushafPageFrame extends StatelessWidget {
  const MushafPageFrame({
    super.key,
    required this.child,
    this.enabled = true,
    this.tone = MushafTone.cream,
    this.inset = 10,
    this.thickness = 3,
    this.overlay = false,
  });

  final Widget child;

  /// مفتاح الإطفاء: النسخة من غير برواز بتعرض الصورة بحافة ذهبية رفيعة بس.
  final bool enabled;

  final MushafTone tone;

  /// بعد الشريط عن حافة الشاشة.
  final double inset;

  /// سُمك الشريط الزمردي.
  final double thickness;

  /// البرواز بيترسم **فوق** الصفحة في هامشها، مش حوالين صندوق ليها.
  /// الصور بتيجي والنص مش واصل للحواف، فالهامش ده مكان البرواز.
  final bool overlay;

  @override
  Widget build(BuildContext context) {
    final bool dark = tone == MushafTone.night;
    final Color gold = dark ? RoyalPalette.goldBright : RoyalPalette.gold;
    final Color emerald = dark ? RoyalPalette.tealSoft : RoyalPalette.teal;
    if (overlay) {
      if (!enabled) return child;
      return Stack(
        children: <Widget>[
          child,
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _RoyalFramePainter(
                  gold: gold,
                  emerald: emerald,
                  inset: inset,
                  thickness: thickness,
                ),
              ),
            ),
          ),
        ],
      );
    }
    if (!enabled) {
      // ورق نظيف بحافة ذهبية رفيعة.
      return Padding(
        padding: EdgeInsets.all(inset + thickness + 2),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: gold.withValues(alpha: 0.55)),
          ),
          child: child,
        ),
      );
    }
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: CustomPaint(
            painter: _RoyalFramePainter(
              gold: gold,
              emerald: emerald,
              inset: inset,
              thickness: thickness,
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.all(inset + thickness + 7),
          child: child,
        ),
      ],
    );
  }
}

class _RoyalFramePainter extends CustomPainter {
  const _RoyalFramePainter({
    required this.gold,
    required this.emerald,
    required this.inset,
    required this.thickness,
  });

  final Color gold;
  final Color emerald;
  final double inset;
  final double thickness;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect outer = Rect.fromLTWH(
      inset,
      inset,
      size.width - inset * 2,
      size.height - inset * 2,
    );
    // الشريط الزمردي العريض: الحافة الذهبية الخارجية، الحشو الزمردي،
    // والحافة الذهبية الداخلية.
    final double band = thickness;
    canvas.drawRRect(
      RRect.fromRectAndRadius(outer, const Radius.circular(6)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = band
        ..color = emerald,
    );
    final Paint goldLine = Paint()
      ..style = PaintingStyle.stroke
      ..color = gold;
    canvas.drawRRect(
      RRect.fromRectAndRadius(outer.deflate(band / 2), const Radius.circular(5)),
      goldLine..strokeWidth = 1.6,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(outer.deflate(-band / 2), const Radius.circular(5)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = gold.withValues(alpha: 0.85),
    );

    // سلسلة نجومات ثمانية جوه الشريط على الأضلاع الأربعة، بتبديل مع معيّنات
    // صغيرة: وحدة هندسية متكرّرة، مش خط سايح.
    final double cy = inset;
    final double step = band * 2.0;
    void chain(double x0, double x1, double y0, double y1) {
      final double len = (x1 - x0).abs() + (y1 - y0).abs();
      final int n = (len / step).floor();
      if (n < 2) return;
      final double gap = len / n;
      for (int i = 1; i < n; i++) {
        final double t = i / n;
        final Offset c = Offset(
          x0 + (x1 - x0) * t,
          y0 + (y1 - y0) * t,
        );
        if (i.isEven) {
          canvas.drawPath(
            _octagram(c, band * 0.30),
            Paint()..color = gold.withValues(alpha: 0.85),
          );
        } else {
          canvas.drawPath(
            royalDiamondPath(c, band * 0.17),
            Paint()..color = gold.withValues(alpha: 0.55),
          );
        }
      }
    }

    final double r = band * 2.1; // نصف قطر وريدة الركن
    chain(outer.left + r, outer.right - r, outer.top, outer.top);
    chain(outer.left + r, outer.right - r, outer.bottom, outer.bottom);
    chain(outer.left, outer.left, outer.top + r, outer.bottom - r);
    chain(outer.right, outer.right, outer.top + r, outer.bottom - r);

    // ورائدات في الأركان الأربعة.
    for (final Offset c in <Offset>[
      Offset(outer.left + band / 2, outer.top + band / 2),
      Offset(outer.right - band / 2, outer.top + band / 2),
      Offset(outer.left + band / 2, outer.bottom - band / 2),
      Offset(outer.right - band / 2, outer.bottom - band / 2),
    ]) {
      _rosette(canvas, c, band * 1.45);
    }

    // خطّان ذهبيان جوّه الشريط: الإطار الداخلي للنص.
    final Rect inner = outer.deflate(band + 3.0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(inner, const Radius.circular(4)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = gold,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(inner.deflate(2.6), const Radius.circular(3)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..color = gold.withValues(alpha: 0.6),
    );
  }

  /// نجمة ثمانية: مربّعان متساويان، واحد مدوّر ٤٥°.
  Path _octagram(Offset c, double r) {
    final Path p = Path();
    for (int i = 0; i < 16; i++) {
      final double a = -math.pi / 2 + i * math.pi / 8;
      final double rr = i.isEven ? r : r * 0.62;
      final Offset pt = c + Offset(math.cos(a), math.sin(a)) * rr;
      if (i == 0) {
        p.moveTo(pt.dx, pt.dy);
      } else {
        p.lineTo(pt.dx, pt.dy);
      }
    }
    return p..close();
  }

  /// وريدة الركن: نجمة ذهبية، قرص زمردي، ونقاط حوالينها.
  void _rosette(Canvas canvas, Offset c, double r) {
    canvas.drawPath(
      _octagram(c, r),
      Paint()..color = gold.withValues(alpha: 0.95),
    );
    canvas.drawCircle(
      c,
      r * 0.46,
      Paint()..color = emerald,
    );
    canvas.drawCircle(
      c,
      r * 0.30,
      Paint()..color = gold.withValues(alpha: 0.9),
    );
    for (int i = 0; i < 8; i++) {
      final double a = i * math.pi / 4 + math.pi / 8;
      canvas.drawCircle(
        c + Offset(math.cos(a), math.sin(a)) * (r * 0.82),
        r * 0.07,
        Paint()..color = gold.withValues(alpha: 0.8),
      );
    }
  }

  @override
  bool shouldRepaint(_RoyalFramePainter old) =>
      old.gold != gold ||
      old.emerald != emerald ||
      old.inset != inset ||
      old.thickness != thickness;
}
