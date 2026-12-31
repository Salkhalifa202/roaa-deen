import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/brand.dart';
import '../widgets/row_chevron.dart';
import 'app_theme.dart';

/// الزخارف الملكية المشتركة بين الرئيسية والأقسام وفهرس السور.
///
/// نفس لغة صفحة المصحف: ذهبي + أخضر مزرق + ورق كريمي. الرسم كله بالكود
/// (`CustomPaint`) — لا صور ولا أصول خارجية ولا إيموجي، فالوحدات تتدرّج مع
/// أي مقاس وتتلوّن مع الوضع الداكن.
/// الباليتات المتاحة للتطبيق كله.
///
/// `cream` = الورق الكريمي والذهبي (الحالي). `white` = أبيض وأخضر، على شكل
/// صفحة مصحف المدينة المطبوعة. التبديل من هنا بس: `RoyalPalette.active`.
enum RoyalPaletteId { cream, white, whitePaper }

/// ألوان باليتة واحدة. كل شاشاتي بتاخد ألوانها من `RoyalPalette`، فالتبديل
/// بين الباليتين مش محتاج لمس أي ويدجت.
class _RoyalSet {
  const _RoyalSet({
    required this.teal,
    required this.tealSoft,
    required this.gold,
    required this.goldDeep,
    required this.goldBright,
    required this.paper,
    required this.paperBottom,
    required this.paperBar,
    required this.paperDeep,
    required this.metaInk,
  });

  final Color teal;
  final Color tealSoft;
  final Color gold;
  final Color goldDeep;
  final Color goldBright;
  final Color paper;

  /// آخر تدرّج الورق (أسفل الشاشة). في الكريمي = `Brand.cream` بالحرف،
  /// عشان التبديل ما يغيّرش ولا بكسل في الشكل الحالي.
  final Color paperBottom;

  /// خلفية شريط المشغّل أسفل الفهرس.
  final Color paperBar;
  final Color paperDeep;

  /// لون السطر الصغير تحت اسم السورة (مكية · ٧ آيات · صفحة ١).
  /// ذهبي غامق درجة أعمق من [goldDeep]: على الورق الكريمي السطر الصغير
  /// بالذهبي العادي بيبهت، ودرجة أغمق بتفضل مقروءة وبتفضل من عيلة الذهبي.
  final Color metaInk;
}

/// ورق كريمي + ذهبي.
const _RoyalSet _creamSet = _RoyalSet(
  teal: Color(0xFF0E3B3A),
  tealSoft: Color(0xFF17514E),
  gold: Brand.gold,
  goldDeep: Brand.goldDeep,
  goldBright: Brand.goldBright,
  paper: Color(0xFFF7F1E1),
  paperBottom: Brand.cream,
  paperBar: Color(0xFFF0E7D9),
  paperDeep: Color(0xFFF0E7D2),
  metaInk: Color(0xFF5D4714),
);

/// ورق أبيض + أخضر: الزخرفة والحدود والأرقام بقت أخضر غامق بدل الذهبي،
/// والورق أبيض صريح زي صفحة المصحف المطبوعة.
const _RoyalSet _whiteSet = _RoyalSet(
  teal: Color(0xFF0E3B3A),
  tealSoft: Color(0xFF17514E),
  gold: Color(0xFF1E5C50),
  goldDeep: Color(0xFF143F38),
  goldBright: Color(0xFF2E7D6B),
  paper: Color(0xFFFFFFFF),
  paperBottom: Color(0xFFF4F6F5),
  paperBar: Color(0xFFF3F6F5),
  paperDeep: Color(0xFFF1F5F3),
  metaInk: Color(0xFF0E2F2A),
);

/// أرضية بيضاء بزخرفة ذهبية زي الكريمي بالحرف — الفرق الوحيد هو لون الورق.
/// عشان مقارنة نظيفة: نفس التخطيط ونفس الذهبي ونفس الخط، والمتغيّر واحد.
const _RoyalSet _whitePaperSet = _RoyalSet(
  teal: Color(0xFF0E3B3A),
  tealSoft: Color(0xFF17514E),
  gold: Brand.gold,
  goldDeep: Brand.goldDeep,
  goldBright: Brand.goldBright,
  paper: Color(0xFFFFFFFF),
  paperBottom: Color(0xFFF7F8F7),
  paperBar: Color(0xFFFFFFFF),
  paperDeep: Color(0xFFF0F1F0),
  metaInk: Color(0xFF5D4714),
);

class RoyalPalette {
  const RoyalPalette._();

  /// الباليتة النشطة. غيّرها هنا وبس.
  static RoyalPaletteId active = RoyalPaletteId.cream;

  static _RoyalSet get _set => switch (active) {
        RoyalPaletteId.white => _whiteSet,
        RoyalPaletteId.whitePaper => _whitePaperSet,
        RoyalPaletteId.cream => _creamSet,
      };

  static Color get teal => _set.teal;
  static Color get tealSoft => _set.tealSoft;
  static Color get gold => _set.gold;
  static Color get goldDeep => _set.goldDeep;
  static Color get goldBright => _set.goldBright;
  static Color get paper => _set.paper;
  static Color get paperBottom => _set.paperBottom;
  static Color get paperBar => _set.paperBar;
  static Color get paperDeep => _set.paperDeep;

  /// لون السطر الصغير: أغمق من الذهبي العادي عشان يبان على الورق الفاتح.
  static Color get metaInk => _set.metaInk;

  /// الذهبي اللي يبان على خلفية الشاشة الحالية.
  static Color goldFor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? goldBright : goldDeep;

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;
}

/// مسار مربّع حول مركز: [radius] للمركز إلى الرأس، و[angle] دوران.
Path royalSquarePath(Offset center, double radius, {double angle = 0}) {
  final Path path = Path();
  for (int i = 0; i < 4; i++) {
    final double a = angle + i * math.pi / 2 + math.pi / 4;
    final Offset p = center + Offset(math.cos(a), math.sin(a)) * radius;
    if (i == 0) {
      path.moveTo(p.dx, p.dy);
    } else {
      path.lineTo(p.dx, p.dy);
    }
  }
  return path..close();
}

/// النجمة الثمانية = مربّعان، أحدهما مدوّر ٤٥°.
List<Path> royalOctagramPaths(Offset center, double radius) => <Path>[
      royalSquarePath(center, radius),
      royalSquarePath(center, radius, angle: math.pi / 4),
    ];

/// مسار معيّن صغير (وحدة زخرفية).
Path royalDiamondPath(Offset center, double half) => Path()
  ..moveTo(center.dx, center.dy - half)
  ..lineTo(center.dx + half, center.dy)
  ..lineTo(center.dx, center.dy + half)
  ..lineTo(center.dx - half, center.dy)
  ..close();

/// إطار النجمة الثمانية حوالين رقم السورة: نجمة ذهبية ممتلئة، وقرص في
/// وسطها يحمل الرقم، وحلقة ذهبية رفيعة على القرص.
class OctagramPainter extends CustomPainter {
  const OctagramPainter({
    required this.gold,
    required this.disc,
    this.filled = true,
  });

  final Color gold;
  final Color disc;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = math.min(size.width, size.height) * 0.47;
    final List<Path> star = royalOctagramPaths(center, radius);

    if (filled) {
      final Paint fill = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            RoyalPalette.goldBright,
            gold,
            RoyalPalette.goldDeep,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      for (final Path p in star) {
        canvas.drawPath(p, fill);
      }
    }

    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = gold.withValues(alpha: 0.9);
    for (final Path p in star) {
      canvas.drawPath(p, stroke);
    }

    // القرص الداخلي دايماً: في النجمة غير الممتلئة بيمنع خطّي المربّعين
    // من المرور في وسط الرقم، وفي الممتلئة بيدي قرص ذهبي حوالين الرقم.
    // نصف قطره أصغر من inradius تقاطع المربّعين (٠٫٦٥r).
    final double discRadius = radius * 0.60;
    canvas.drawCircle(center, discRadius, Paint()..color = disc);
    if (filled) {
      canvas.drawCircle(
        center,
        discRadius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9
          ..color = gold.withValues(alpha: 0.75),
      );
    }
  }

  @override
  bool shouldRepaint(OctagramPainter old) =>
      old.gold != gold || old.disc != disc || old.filled != filled;
}

/// نجمة ثمانية وفي وسطها رقم. [label] بييجي بأرقام عربية-هندية جاهزة.
class OctagramMedallion extends StatelessWidget {
  const OctagramMedallion({
    super.key,
    required this.label,
    this.size = 52,
    this.filled = true,
    this.gold,
    this.disc,
    this.labelColor,
    this.labelSize,
  });

  final String label;
  final double size;
  final bool filled;
  final Color? gold;
  final Color? disc;
  final Color? labelColor;
  final double? labelSize;

  @override
  Widget build(BuildContext context) {
    final Color accent = gold ?? RoyalPalette.goldFor(context);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: OctagramPainter(
          gold: accent,
          disc: disc ?? Theme.of(context).colorScheme.surface,
          filled: filled,
        ),
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(size * 0.22),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: AppTheme.uiFont,
                  fontSize: labelSize ?? size * 0.30,
                  height: 1.0,
                  fontWeight: FontWeight.w700,
                  color: labelColor ?? accent,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// أيقونة الكعبة المكية — خطوط لا تعبئة: مكعّب بخطوطه وحزامه وبابه.
class KaabaPainter extends CustomPainter {
  const KaabaPainter({required this.body, required this.accent});

  final Color body;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = body;

    // الواجهة والسطح العلوي بمنظور بسيط.
    final Rect face = Rect.fromLTRB(w * 0.12, h * 0.34, w * 0.88, h * 0.92);
    canvas.drawRect(face, line);
    canvas.drawLine(Offset(w * 0.12, h * 0.34), Offset(w * 0.28, h * 0.12), line);
    canvas.drawLine(Offset(w * 0.88, h * 0.34), Offset(w * 0.72, h * 0.12), line);
    canvas.drawLine(Offset(w * 0.28, h * 0.12), Offset(w * 0.72, h * 0.12), line);
    // حزام الكسوة.
    canvas.drawLine(Offset(w * 0.12, h * 0.46), Offset(w * 0.88, h * 0.46), line);
    // الباب.
    canvas.drawRect(
      Rect.fromLTRB(w * 0.56, h * 0.60, w * 0.72, h * 0.92),
      line,
    );
    // نقطة ذهبية على الحزام.
    canvas.drawCircle(Offset(w * 0.30, h * 0.46), w * 0.035, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(KaabaPainter old) =>
      old.body != body || old.accent != accent;
}

/// أيقونة المسجد النبوي المدني — خطوط لا تعبئة: قبة مدبّبة وقاعدة ومئذنة.
class MosquePainter extends CustomPainter {
  const MosquePainter({required this.body, required this.accent});

  final Color body;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = body;

    // القاعدة.
    canvas.drawRect(Rect.fromLTRB(w * 0.06, h * 0.66, w * 0.94, h * 0.92), line);
    // القبة.
    final Path dome = Path()
      ..moveTo(w * 0.20, h * 0.66)
      ..quadraticBezierTo(w * 0.22, h * 0.32, w * 0.50, h * 0.20)
      ..quadraticBezierTo(w * 0.78, h * 0.32, w * 0.80, h * 0.66);
    canvas.drawPath(dome, line);
    // المئذنة.
    canvas.drawLine(Offset(w * 0.88, h * 0.30), Offset(w * 0.88, h * 0.92), line);
    canvas.drawLine(Offset(w * 0.83, h * 0.30), Offset(w * 0.93, h * 0.30), line);
    // الباب.
    final Path door = Path()
      ..moveTo(w * 0.42, h * 0.92)
      ..lineTo(w * 0.42, h * 0.82)
      ..quadraticBezierTo(w * 0.50, h * 0.74, w * 0.58, h * 0.82)
      ..lineTo(w * 0.58, h * 0.92);
    canvas.drawPath(door, line);
    // القمة الذهبية.
    canvas.drawLine(Offset(w * 0.50, h * 0.20), Offset(w * 0.50, h * 0.10), line);
    canvas.drawCircle(Offset(w * 0.50, h * 0.08), w * 0.04, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(MosquePainter old) =>
      old.body != body || old.accent != accent;
}

/// علامة مكان النزول: الكعبة للسور المكية، والمسجد النبوي للمدنية.
class RevelationGlyph extends StatelessWidget {
  const RevelationGlyph({super.key, required this.isMeccan, this.size = 16});

  final bool isMeccan;
  final double size;

  @override
  Widget build(BuildContext context) {
    final bool dark = RoyalPalette.isDark(context);
    final Color accent = RoyalPalette.goldFor(context);
    // الشكل هو اللي بيفرّق مكية من مدنية، مش اللون: الأيقونتين بنفس حبر
    // سطر البيانات عشان السطر يتقرا وحدة واحدة.
    final Color body = dark ? const Color(0xFFE8E2D2) : RoyalPalette.metaInk;
    return Semantics(
      label: isMeccan ? 'مكية' : 'مدنية',
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: isMeccan
              ? KaabaPainter(body: body, accent: accent)
              : MosquePainter(body: body, accent: accent),
        ),
      ),
    );
  }
}

/// فاصل ملكي: خط ذهبي رفيع في وسطه معيّن ونجمتان صغيرتان.
class RoyalRulePainter extends CustomPainter {
  const RoyalRulePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double y = size.height / 2;
    final double mid = size.width / 2;
    final double gap = math.min(size.height * 1.6, size.width * 0.12);
    final Paint line = Paint()
      ..strokeWidth = 0.9
      ..color = color.withValues(alpha: 0.55);
    canvas.drawLine(Offset(0, y), Offset(mid - gap, y), line);
    canvas.drawLine(Offset(mid + gap, y), Offset(size.width, y), line);
    canvas.drawPath(
      royalDiamondPath(Offset(mid, y), size.height * 0.42),
      Paint()..color = color,
    );
    final Paint dot = Paint()..color = color.withValues(alpha: 0.85);
    canvas.drawPath(royalDiamondPath(Offset(mid - gap * 0.62, y), size.height * 0.20), dot);
    canvas.drawPath(royalDiamondPath(Offset(mid + gap * 0.62, y), size.height * 0.20), dot);
  }

  @override
  bool shouldRepaint(RoyalRulePainter old) => old.color != color;
}

class RoyalRule extends StatelessWidget {
  const RoyalRule({super.key, this.height = 12, this.color});

  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: RoyalRulePainter(
          color: color ?? RoyalPalette.goldFor(context),
        ),
      ),
    );
  }
}

/// أركان مزخرفة: زاوية مزدوجة الخط في كل ركن من أركان المساحة.
class RoyalCornersPainter extends CustomPainter {
  const RoyalCornersPainter({required this.color, this.inset = 6, this.arm = 18});

  final Color color;
  final double inset;
  final double arm;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = color;
    final Paint dot = Paint()..color = color;
    final List<List<double>> corners = <List<double>>[
      <double>[1, 1],
      <double>[-1, 1],
      <double>[1, -1],
      <double>[-1, -1],
    ];
    for (final List<double> c in corners) {
      final double x = c[0] > 0 ? inset : size.width - inset;
      final double y = c[1] > 0 ? inset : size.height - inset;
      final double dx = c[0] * arm;
      final double dy = c[1] * arm;
      final Path corner = Path()
        ..moveTo(x + dx, y)
        ..lineTo(x, y)
        ..lineTo(x, y + dy);
      canvas.drawPath(corner, line);
      canvas.drawPath(royalDiamondPath(Offset(x, y), 2.6), dot);
      // خط داخلي أقصر.
      final Path inner = Path()
        ..moveTo(x + dx * 0.62, y + c[1] * 3)
        ..lineTo(x + c[0] * 3, y + c[1] * 3)
        ..lineTo(x + c[0] * 3, y + dy * 0.62);
      canvas.drawPath(
        inner,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7
          ..color = color.withValues(alpha: 0.55),
      );
    }
  }

  @override
  bool shouldRepaint(RoyalCornersPainter old) =>
      old.color != color || old.inset != inset || old.arm != arm;
}

/// ورق القسم: تدرّج كريمي (أو داكن) وأركان مزخرفة، خلفية موحّدة لكل شاشة.
class RoyalPaper extends StatelessWidget {
  const RoyalPaper({super.key, required this.child, this.padding = EdgeInsets.zero});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final bool dark = RoyalPalette.isDark(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? const <Color>[Color(0xFF0B0B0C), Color(0xFF151517)]
              : <Color>[RoyalPalette.paper, RoyalPalette.paperBottom],
        ),
      ),
      child: CustomPaint(
        painter: RoyalCornersPainter(
          color: RoyalPalette.goldFor(context).withValues(alpha: 0.45),
          inset: 4,
          arm: 22,
        ),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// عنوان القسم: نص كبير بخط كوفي حديث وفاصل ذهبي تحته.
///
/// اتغيّر من خرطوشة خضراء بمعيّنات على الطرفين بعد ملاحظة سيد: الخرطوشة
/// كانت أكبر من الاسم والزخرفة الخضراء بتزحمه. العنوان دلوقتي هو البطل،
/// والفاصل الذهبي هو الزخرفة.
/// الشريط الأخضر العلوي: عنوان القسم على أرضية خضرا، وسهم رجوع لو الشاشة
/// متدفوعة. نفس شكل شريط الرئيسية عشان التطبيق يبقى عيلة واحدة.
class RoyalBand extends StatelessWidget {
  const RoyalBand({
    super.key,
    required this.title,
    this.onBack,
    this.actions = const <Widget>[],
    this.titleFont,
    this.titleSize,
    this.titleWeight,
  });

  final String title;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final String? titleFont;
  final double? titleSize;
  final FontWeight? titleWeight;

  @override
  Widget build(BuildContext context) {
    final double side = onBack != null || actions.isNotEmpty ? 48 : 12;
    return Column(
      children: <Widget>[
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[Color(0xFF17514E), Color(0xFF0E3B3A)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(18)),
          ),
          child: Row(
            children: <Widget>[
              SizedBox(
                width: side,
                child: onBack == null
                    ? null
                    : IconButton(
                        tooltip: 'رجوع',
                        onPressed: onBack,
                        icon: const Icon(
                          Icons.arrow_forward_rounded,
                          color: Brand.cream,
                        ),
                      ),
              ),
              Expanded(
                child: Center(
                  child: RoyalCartouche(
                    title: title,
                    fontFamily: titleFont,
                    fontSize: titleSize,
                    fontWeight: titleWeight,
                    color: Brand.cream,
                  ),
                ),
              ),
              SizedBox(
                width: side,
                child: actions.isEmpty
                    ? null
                    : IconTheme(
                        data: const IconThemeData(color: Brand.cream),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: actions,
                        ),
                      ),
              ),
            ],
          ),
        ),
        Container(height: 1, color: Brand.gold.withValues(alpha: 0.45)),
      ],
    );
  }
}

class RoyalCartouche extends StatelessWidget {
  const RoyalCartouche({
    super.key,
    required this.title,
    this.dense = false,
    this.fontFamily,
    this.fontSize,
    this.fontWeight,
    this.color,
  });

  final String title;
  final bool dense;

  /// لون العنوان لو الخرطوشة على أرضية غامقة (الشريط الأخضر): كريمي.
  final Color? color;

  /// خط العنوان لو غير خط الأقسام الافتراضي. مستخدم في «أسماء الله الحسنى»:
  /// خط العناوين (ReemKufi) بيلزق حاء «الحسنى» في سينها فبتتقري «السنى»،
  /// والاسم ما ينفعش يتقرا غلط.
  final String? fontFamily;

  /// مقاس/وزن العنوان لو الخط المحوّل بصرياً أصغر أو أخف من خط الأقسام.
  final double? fontSize;
  final FontWeight? fontWeight;

  @override
  Widget build(BuildContext context) {
    final bool dark = RoyalPalette.isDark(context);
    // العناوين الطويلة («أسماء الله الحسنى») كانت بتتقص عند آخر حرف.
    // FittedBox بيصغّر العنوان لما يزيد عن العرض بدل ما يقطعه.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        title,
        maxLines: 1,
        softWrap: false,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: fontFamily ?? AppTheme.titleFont,
          fontSize: fontSize ?? (dense ? 17 : 23),
          height: 1.25,
          fontWeight: fontWeight ?? FontWeight.w700,
          letterSpacing: 0,
          color: color ?? (dark ? RoyalPalette.paper : RoyalPalette.teal),
        ),
      ),
    );
  }
}

/// كارت ملكي: ورق بحدّ ذهبي رفيع وأركان مزخرفة.
class RoyalCard extends StatelessWidget {
  const RoyalCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = EdgeInsets.zero,
    this.radius = 16,
    this.ornaments = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final double radius;
  final bool ornaments;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color gold = RoyalPalette.goldFor(context);
    final BorderRadius shape = BorderRadius.circular(radius);
    return Material(
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: shape,
        side: BorderSide(
          color: gold.withValues(alpha: RoyalPalette.isDark(context) ? 0.42 : 0.32),
          width: 0.9,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: CustomPaint(
          foregroundPainter: ornaments
              ? RoyalCornersPainter(
                  color: gold.withValues(alpha: 0.38),
                  inset: 3,
                  arm: 8,
                )
              : null,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// عنوان قسم في الرئيسية: خرطوشة وبجانبها إجراء اختياري («فتح» / «الكل»).
class RoyalSectionHeader extends StatelessWidget {
  const RoyalSectionHeader({
    super.key,
    required this.title,
    this.action,
    this.onAction,
  });

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Flexible(child: RoyalCartouche(title: title)),
        const Spacer(),
        if (action != null)
          TextButton(
            onPressed: onAction,
            child: Text(action!),
          ),
      ],
    );
  }
}

/// صفّ يفتح قسماً: معيّن ذهبي فيه الأيقونة، وعنوان ووصف، وسهم.
class RoyalLinkCard extends StatelessWidget {
  const RoyalLinkCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final Color gold = RoyalPalette.goldFor(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RoyalCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 40,
              height: 40,
              child: CustomPaint(
                painter: OctagramPainter(
                  gold: gold,
                  disc: theme.colorScheme.surface,
                  filled: false,
                ),
                child: Center(
                  child: Icon(icon, size: 19, color: gold),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing ??
                RowChevron(size: 18, color: theme.colorScheme.secondary),
          ],
        ),
      ),
    );
  }
}

/// هيكل قسم: ورق ملكي، رأس فيه سهم الرجوع وخرطوشة العنوان، وفاصل ذهبي.
class RoyalSectionScaffold extends StatelessWidget {
  const RoyalSectionScaffold({
    super.key,
    required this.title,
    required this.child,
    this.actions = const <Widget>[],
    this.showBack,
    this.titleFont,
    this.titleSize,
    this.titleWeight,
    this.band = false,
  });

  final String title;
  final Widget child;
  final List<Widget> actions;

  /// شريط أخضر علوي بدل الخرطوشة على الورق: نفس اتجاه الشاشة الرئيسية.
  final bool band;

  /// خط خرطوشة العنوان، لو القسم محتاج خطاً غير الافتراضي.
  final String? titleFont;
  final double? titleSize;
  final FontWeight? titleWeight;

  /// يُمرَّر صريحاً في الصور لأن `canPop` ما بيعرفش الراوتر في الاختبار.
  final bool? showBack;

  @override
  Widget build(BuildContext context) {
    final bool canPop = showBack ?? Navigator.of(context).canPop();
    final double sideWidth = canPop ? 48 : 12;
    return Scaffold(
      body: RoyalPaper(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: <Widget>[
              if (band)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: <Color>[Color(0xFF17514E), Color(0xFF0E3B3A)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius:
                        BorderRadius.vertical(bottom: Radius.circular(18)),
                  ),
                  child: Row(
                    children: <Widget>[
                      SizedBox(
                        width: sideWidth,
                        child: canPop
                            ? IconButton(
                                tooltip: 'رجوع',
                                onPressed: () => Navigator.of(context).maybePop(),
                                icon: const Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Brand.cream,
                                ),
                              )
                            : null,
                      ),
                      Expanded(
                        child: Center(
                          child: RoyalCartouche(
                            title: title,
                            fontFamily: titleFont,
                            fontSize: titleSize,
                            fontWeight: titleWeight,
                            color: Brand.cream,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: sideWidth,
                        child: actions.isEmpty
                            ? null
                            : IconTheme(
                                data: const IconThemeData(color: Brand.cream),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: actions,
                                ),
                              ),
                      ),
                    ],
                  ),
                )
              else
                Padding(
                padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
                child: Row(
                  children: <Widget>[
                    SizedBox(
                      width: sideWidth,
                      child: canPop
                          ? IconButton(
                              tooltip: 'رجوع',
                              onPressed: () => Navigator.of(context).maybePop(),
                              icon: const Icon(Icons.arrow_forward_rounded),
                            )
                          : null,
                    ),
                    Expanded(
                      child: Center(
                        child: RoyalCartouche(
                          title: title,
                          fontFamily: titleFont,
                          fontSize: titleSize,
                          fontWeight: titleWeight,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: sideWidth,
                      child: actions.isEmpty
                          ? null
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: actions,
                            ),
                    ),
                  ],
                ),
              ),
              if (band)
                Container(height: 1, color: Brand.gold.withValues(alpha: 0.45))
              else ...<Widget>[
                const SizedBox(height: 6),
                const RoyalRule(height: 10),
              ],
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

/// شريط علوي ملكي للشاشات الداخلية (قارئ الذكر، المفضّلة، البحث، تفصيل
/// الاسم والحديث، الإشعارات): خرطوشة العنوان وفاصل ذهبي تحت الشريط.
PreferredSizeWidget royalAppBar(
  BuildContext context, {
  required String title,
  List<Widget> actions = const <Widget>[],
}) {
  return AppBar(
    backgroundColor: Colors.transparent,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: true,
    actions: actions,
    title: RoyalCartouche(title: title, dense: true),
    bottom: const PreferredSize(
      preferredSize: Size.fromHeight(12),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12),
        child: RoyalRule(height: 10),
      ),
    ),
  );
}
