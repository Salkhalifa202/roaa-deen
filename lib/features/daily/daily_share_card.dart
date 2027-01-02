import 'package:material_ui/material_ui.dart';

import '../../core/brand.dart';
import '../../core/strings.dart';
import 'daily_content.dart';

/// كارت «آية وحديث اليوم» الذهبي — ١٠٨٠×١٣٥٠، بيتصوّر من الشجرة نفسها
/// بمقاس الإخراج من غير تكبير، زي كارت الصلاة وكارت الأذكار.
class DailyShareCard extends StatelessWidget {
  const DailyShareCard({
    super.key,
    required this.verse,
    required this.hadith,
    this.width = 1080,
  });

  final DailyVerse? verse;
  final DailyHadith? hadith;
  final double width;

  double get _height => width * 1.25;

  @override
  Widget build(BuildContext context) {
    final double pad = width * 0.072;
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
              colors: <Color>[Color(0xFF1B1710), Brand.ink],
            ),
          ),
          child: Stack(
            children: <Widget>[
              Positioned(
                top: -_height * 0.22,
                left: -width * 0.15,
                right: -width * 0.15,
                child: Container(
                  height: _height * 0.6,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: <Color>[
                        Brand.gold.withValues(alpha: 0.22),
                        Brand.gold.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.all(width * 0.028),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Brand.gold.withValues(alpha: 0.35),
                        width: width * 0.0022,
                      ),
                      borderRadius: BorderRadius.circular(width * 0.035),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: pad,
                  vertical: pad * 0.9,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _header(),
                    // الكتلتين مع بعض في وسط الكارت بمقاس يملأ المساحة؛
                    // فصلهم في منطقتين ساب فراغ كبير في نص الكارت.
                    Expanded(
                      // المحتوى بيتصغّر لو مالقاش مساحة بدل ما يتقص:
                      // آية طويلة + حديث طويل كانوا بيطلّعوا تجاوز ١٩px.
                      // العرض بيتحدد من الـLayoutBuilder عشان الصفوف جوه
                      // الكارت محتاجة عرض محدود، والـFittedBox بيصغّر الطول بس.
                      child: LayoutBuilder(
                        builder: (BuildContext context, BoxConstraints c) => Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(
                            width: c.maxWidth,
                            child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            if (verse != null) _verseBlock(verse!),
                            if (verse != null && hadith != null) ...<Widget>[
                              SizedBox(height: width * 0.045),
                              _diamondRule(),
                              SizedBox(height: width * 0.04),
                            ],
                            if (hadith != null) _hadithBlock(hadith!),
                          ],
                        ),
                          ),
                        ),
                        ),
                      ),
                    ),
                    _footer(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: <Widget>[
        Image.asset(Brand.markAsset, width: width * 0.085),
        SizedBox(width: width * 0.026),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              Brand.appNameAr,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: width * 0.048,
                fontWeight: FontWeight.w700,
                color: Brand.goldBright,
                height: 1.1,
              ),
            ),
            Text(
              Brand.tagline,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: width * 0.021,
                color: Colors.white54,
                height: 1.4,
              ),
            ),
          ],
        ),
        const Spacer(),
        Text(
          S.dailyTitle,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: width * 0.023,
            color: Brand.gold.withValues(alpha: 0.75),
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }

  Widget _verseBlock(DailyVerse v) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        _label(S.dailyVerseTitle),
        SizedBox(height: width * 0.03),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: width - width * 0.144,
            child: Text(
              v.text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'AmiriQuran',
                fontSize: width * 0.062,
                height: 2.0,
                color: const Color(0xFFF7F2E4),
              ),
            ),
          ),
        ),
        SizedBox(height: width * 0.018),
        Text(
          v.reference,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: width * 0.026,
            color: Brand.gold.withValues(alpha: 0.9),
          ),
        ),
      ],
    );
  }

  Widget _hadithBlock(DailyHadith h) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        _label(S.dailyHadithTitle),
        SizedBox(height: width * 0.024),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: width - width * 0.144,
            child: Text(
              h.matn,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: width * 0.052,
                height: 1.9,
                color: const Color(0xFFEDE7D8),
              ),
            ),
          ),
        ),
        SizedBox(height: width * 0.018),
        Text(
          h.reference,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: width * 0.026,
            color: Colors.white60,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _label(String text) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Container(
          width: width * 0.05,
          height: width * 0.0018,
          color: Brand.gold.withValues(alpha: 0.55),
        ),
        SizedBox(width: width * 0.014),
        Text(
          text,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: width * 0.028,
            fontWeight: FontWeight.w600,
            color: Brand.gold.withValues(alpha: 0.9),
            letterSpacing: 0.4,
          ),
        ),
        SizedBox(width: width * 0.014),
        Container(
          width: width * 0.05,
          height: width * 0.0018,
          color: Brand.gold.withValues(alpha: 0.55),
        ),
      ],
    );
  }

  Widget _diamondRule() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Container(
            height: width * 0.0016,
            color: Brand.gold.withValues(alpha: 0.28),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: width * 0.014),
          child: Transform.rotate(
            angle: 0.7854,
            child: Container(
              width: width * 0.014,
              height: width * 0.014,
              decoration: BoxDecoration(
                border: Border.all(
                  color: Brand.gold.withValues(alpha: 0.7),
                  width: width * 0.0022,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: width * 0.0016,
            color: Brand.gold.withValues(alpha: 0.28),
          ),
        ),
      ],
    );
  }

  Widget _footer() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Image.asset(Brand.markAsset, width: width * 0.04),
        SizedBox(width: width * 0.014),
        Text(
          Brand.appNameAr,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: width * 0.03,
            fontWeight: FontWeight.w600,
            color: Brand.goldBright.withValues(alpha: 0.95),
            letterSpacing: 0.3,
          ),
        ),
        SizedBox(width: width * 0.018),
        Text(
          Brand.packageId,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: width * 0.018,
            color: Colors.white24,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}
