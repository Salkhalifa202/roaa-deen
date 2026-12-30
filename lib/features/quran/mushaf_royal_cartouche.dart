// زخرفة الصفحة اللي بقت على التطبيق: خرطوشة السورة، ورقم الصفحة، والجزء
// والحزب — لأن الصفحة بقت نص شفاف من غير أي زخرفة مطبوعة.
//
// كل الزخرفة من primitives `lib/theme/royal_ornament.dart`، والاسم من خط
// `SurahName` بالوصلة `surahNNN`.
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
    final Color disc = dark ? const Color(0xFF121614) : RoyalPalette.teal;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        FractionallySizedBox(
          widthFactor: widthFactor,
          child: SizedBox(
            height: height,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: dark
                      ? const <Color>[Color(0xFF15302E), Color(0xFF0E2322)]
                      : const <Color>[RoyalPalette.teal, RoyalPalette.tealSoft],
                ),
                border: Border.all(color: gold, width: 1.2),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: <Widget>[
                  SizedBox(width: height * 0.10),
                  OctagramMedallion(
                    label: '',
                    size: height * 0.66,
                    gold: gold,
                    disc: disc,
                  ),
                  Expanded(child: _rule(gold)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: height * 0.12),
                    child: Text(
                      surahNameGlyph(surahNumber),
                      textDirection: TextDirection.rtl,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontFamily: 'SurahName',
                        fontFamilyFallback: const <String>['Amiri'],
                        fontSize: height * 0.52,
                        height: 1.0,
                        color: gold,
                      ),
                    ),
                  ),
                  Expanded(child: _rule(gold)),
                  OctagramMedallion(
                    label: '',
                    size: height * 0.66,
                    gold: gold,
                    disc: disc,
                  ),
                  SizedBox(width: height * 0.10),
                ],
              ),
            ),
          ),
        ),
        if (showMeta) ...<Widget>[
          SizedBox(height: height * 0.10),
          Text(
            '${isMeccan ? 'مكية' : 'مدنية'} · ${arabicNumber(ayahCount)} آية',
            style: TextStyle(
              fontFamily: AppTheme.uiFont,
              fontSize: height * 0.20,
              height: 1.0,
              letterSpacing: 0.3,
              color: gold.withValues(alpha: 0.9),
            ),
          ),
        ],
      ],
    );
  }

  Widget _rule(Color gold) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Container(
          height: 0.8,
          color: gold.withValues(alpha: 0.55),
        ),
      );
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
            filled: true,
            gold: gold,
            disc: disc,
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
