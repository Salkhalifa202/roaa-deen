// زخرفة الصفحة اللي بقت على التطبيق: خرطوشة السورة، ورقم الصفحة، والجزء
// والحزب — لأن الصفحة بقت نص شفاف من غير أي زخرفة مطبوعة.
//
// كل الزخرفة من primitives `lib/theme/royal_ornament.dart`، والاسم من خط
// `SurahName` بالوصلة `surahNNN`.
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import '../../theme/app_theme.dart';
import '../../theme/royal_ornament.dart';
import 'mushaf_ornament.dart';
import 'mushaf_page_frame.dart';

/// خرطوشة السورة: شريط زمردي بإطار ذهبي، ونجمة ثمانية على كل طرف، والاسم
/// في النص بخط الثلث.
class RoyalSurahCartouche extends StatelessWidget {
  const RoyalSurahCartouche({
    super.key,
    required this.surahNumber,
    required this.name,
    required this.ayahCount,
    required this.isMeccan,
    this.tone = MushafTone.cream,
    this.height = 60,
    this.widthFactor = 0.86,
    this.showMeta = true,
  });

  final int surahNumber;
  final String name;
  final int ayahCount;
  final bool isMeccan;
  final MushafTone tone;
  final double height;
  final double widthFactor;

  /// سطر «مدينة · ٦٤ آية» تحت الشريط.
  final bool showMeta;

  @override
  Widget build(BuildContext context) {
    final bool dark = tone == MushafTone.night;
    final Color gold = dark ? RoyalPalette.goldBright : RoyalPalette.gold;
    final Color emerald = dark ? const Color(0xFF123230) : RoyalPalette.teal;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: widthFactor * 400),
          child: SizedBox(
            height: height,
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints c) {
                final Path path = _cartouchePath(
                  Size(c.maxWidth, height),
                  tip: height * 0.62,
                );
                return Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _CartouchePainter(
                          path: path,
                          gold: gold,
                          emerald: emerald,
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: ClipPath(
                        clipper: _PathClipper(path),
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: height * 0.5,
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                // الاسم بخط عربي عادي بحجم كبير: شكل «سُورَةُ»
                                // الملزوق في خط الأسماء بيتشابك مع الاسم في
                                // الأحجام الكبيرة، فبنكتب الاسم لوحده.
                                name,
                                textDirection: TextDirection.rtl,
                                maxLines: 1,
                                softWrap: false,
                                style: TextStyle(
                                  fontFamily: AppTheme.titleFont,
                                  fontFamilyFallback: const <String>['Amiri'],
                                  fontSize: height * 0.74,
                                  height: 1.0,
                                  fontWeight: FontWeight.w700,
                                  color: gold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        if (showMeta) ...<Widget>[
          SizedBox(height: height * 0.16),
          Text(
            '${isMeccan ? 'مكية' : 'مدنية'} · ${arabicNumber(ayahCount)} آية',
            style: TextStyle(
              fontFamily: AppTheme.uiFont,
              fontSize: height * 0.19,
              height: 1.0,
              letterSpacing: 0.3,
              color: gold.withValues(alpha: 0.9),
            ),
          ),
        ],
      ],
    );
  }

  /// شكل الخرطوشة: مستطيل بطرفين مدبّبين مقوّسين — مش بلوك لون.
  static Path _cartouchePath(Size s, {required double tip}) {
    final double w = s.width;
    final double h = s.height;
    final double top = h * 0.08;
    final double bottom = h * 0.92;
    final Path p = Path();
    p.moveTo(0, h / 2);
    p.quadraticBezierTo(tip * 0.42, top, tip, top);
    p.lineTo(w - tip, top);
    p.quadraticBezierTo(w - tip * 0.42, top, w, h / 2);
    p.quadraticBezierTo(w - tip * 0.42, bottom, w - tip, bottom);
    p.lineTo(tip, bottom);
    p.quadraticBezierTo(tip * 0.42, bottom, 0, h / 2);
    return p..close();
  }

}

/// سطر أسفل الصفحة: اسم الجزء، رقم الصفحة في نجمة ثمانية، وعلامة الحزب.
class MushafPageFooter extends StatelessWidget {
  const MushafPageFooter({
    super.key,
    required this.pageNumber,
    required this.juzName,
    required this.hizb,
    this.tone = MushafTone.cream,
    this.height = 40,
  });

  final int pageNumber;
  final String juzName;
  final int hizb;
  final MushafTone tone;
  final double height;

  @override
  Widget build(BuildContext context) {
    final bool dark = tone == MushafTone.night;
    final Color gold = dark ? RoyalPalette.goldBright : RoyalPalette.gold;
    final Color disc = dark ? const Color(0xFF121614) : RoyalPalette.paper;
    final TextStyle small = TextStyle(
      fontFamily: AppTheme.uiFont,
      fontSize: height * 0.28,
      height: 1.0,
      color: gold.withValues(alpha: 0.92),
    );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 18, vertical: height * 0.12),
      child: Row(
        children: <Widget>[
          Text(juzName, style: small),
          const Spacer(),
          OctagramMedallion(
            label: arabicNumber(pageNumber),
            size: height,
            filled: false,
            gold: gold,
            // من غير قرص غامق ورا النجمة: النجمة ذهبية نضيفة.
            disc: Colors.transparent,
            labelColor: gold,
            labelSize: height * 0.34,
          ),
          const Spacer(),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              CustomPaint(
                size: Size(height * 0.42, height * 0.42),
                painter: _Diamond(gold.withValues(alpha: 0.85)),
              ),
              SizedBox(width: height * 0.12),
              Text('حزب ${arabicNumber(hizb)}', style: small),
            ],
          ),
        ],
      ),
    );
  }
}

class _Diamond extends CustomPainter {
  const _Diamond(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      royalDiamondPath(
        Offset(size.width / 2, size.height / 2),
        size.width / 2,
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Diamond old) => old.color != color;
}


class _PathClipper extends CustomClipper<Path> {
  const _PathClipper(this.path);

  final Path path;

  @override
  Path getClip(Size size) => path;

  @override
  bool shouldReclip(_PathClipper old) => old.path != path;
}

/// رسم الخرطوشة: تدرّج زمردي، حدّ ذهبي مزدوج، ونجمتان على الطرفين المدبّبين.
class _CartouchePainter extends CustomPainter {
  const _CartouchePainter({
    required this.path,
    required this.gold,
    required this.emerald,
  });

  final Path path;
  final Color gold;
  final Color emerald;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[emerald, emerald.withValues(alpha: 0.82)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = gold,
    );
    canvas.save();
    canvas.clipPath(path);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = gold.withValues(alpha: 0.55),
    );
    canvas.restore();
    // نجمتان على الطرفين.
    for (final Offset c in <Offset>[
      Offset(size.height * 0.30, size.height / 2),
      Offset(size.width - size.height * 0.30, size.height / 2),
    ]) {
      canvas.drawPath(
        _star(c, size.height * 0.20),
        Paint()..color = gold.withValues(alpha: 0.9),
      );
      canvas.drawCircle(
        c,
        size.height * 0.07,
        Paint()..color = emerald,
      );
    }
  }

  Path _star(Offset c, double r) {
    final Path p = Path();
    for (int i = 0; i < 16; i++) {
      final double a = -math.pi / 2 + i * math.pi / 8;
      final double rr = i.isEven ? r : r * 0.6;
      final Offset pt = c + Offset(math.cos(a), math.sin(a)) * rr;
      if (i == 0) {
        p.moveTo(pt.dx, pt.dy);
      } else {
        p.lineTo(pt.dx, pt.dy);
      }
    }
    return p..close();
  }

  @override
  bool shouldRepaint(_CartouchePainter old) =>
      old.gold != gold || old.emerald != emerald || old.path != path;
}
