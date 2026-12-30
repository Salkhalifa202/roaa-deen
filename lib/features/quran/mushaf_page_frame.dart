// أوضاع صفحة المصحف: أبيض / كريمي / ليلي، وألوان الورق والحبر والتظليل
// لكل وضع. الصفحة صورة، فالوضع بيتعمل بمعالجة لونية وقت العرض.
import 'package:material_ui/material_ui.dart';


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
        MushafTone.cream => const Color(0xFFF7F1E1),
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
