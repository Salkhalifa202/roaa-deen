import 'package:material_ui/material_ui.dart';

import '../../core/brand.dart';
import '../../theme/app_theme.dart';
import '../nawawi/nawawi_format.dart' show arabicDigits;

/// كارت مشاركة آية — ١٠٨٠×١٣٥٠.
///
/// النص هو نفسه اللي في المصحف (تنزيل تنزيل)، والمرجع اسم السورة ورقم الآية
/// بأرقام عربية-هندية زي باقي التطبيق.
class AyahShareCard extends StatelessWidget {
  const AyahShareCard({
    super.key,
    required this.surahName,
    required this.ayahNumber,
    required this.text,
    this.width = 1080,
  });

  final String surahName;
  final int ayahNumber;
  final String text;
  final double width;

  double get _height => width * 1.25;

  @override
  Widget build(BuildContext context) {
    final double pad = width * 0.075;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SizedBox(
        width: width,
        height: _height,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Color(0xFF14231C), Brand.ink],
            ),
          ),
          child: Stack(
            children: <Widget>[
              Positioned(
                top: -_height * 0.2,
                left: -width * 0.15,
                right: -width * 0.15,
                child: Container(
                  height: _height * 0.55,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: <Color>[
                        Brand.gold.withValues(alpha: 0.2),
                        Brand.gold.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(pad),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        // اسم السورة ممكن يطول (آل عمران، الأنعام…)، والكارت
                        // بيتصغّر لعرض صغير في بعض الاستخدامات. Flexible +
                        // ellipsis بيمنعوا overflow بدل ما النص يتقطع برّه.
                        Flexible(
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: width * 0.028,
                              vertical: width * 0.012,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Brand.gold.withValues(alpha: 0.55),
                              ),
                              borderRadius: BorderRadius.circular(width),
                            ),
                            child: Text(
                              'سورة $surahName · ${arabicDigits('$ayahNumber')}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: width * 0.03,
                                color: Brand.gold,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      text,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontFamily: AppTheme.textFont,
                        fontSize: width * 0.052,
                        height: 2.1,
                        color: const Color(0xFFF3EFE4),
                      ),
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          Brand.appNameAr,
                          style: TextStyle(
                            fontSize: width * 0.026,
                            color: Brand.gold.withValues(alpha: 0.9),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'المصحف الشريف',
                          style: TextStyle(
                            fontSize: width * 0.022,
                            color: const Color(0xFFF3EFE4).withValues(
                              alpha: 0.55,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
