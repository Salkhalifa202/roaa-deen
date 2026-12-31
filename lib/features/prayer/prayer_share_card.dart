import 'package:material_ui/material_ui.dart';

import '../../core/brand.dart';
import '../../core/strings.dart';

/// كارت الصلاة الذهبي: الصلاة القادمة ووقتها، التاريخ الهجري، المدينة،
/// وعلامة «تطبيق رُؤى».
///
/// نفس انضباط كارت الأذكار: ويدجت حقيقي بيتصوّر من شجرة الواجهة نفسها
/// بمقاس الإخراج (1080×1350) من غير أي تكبير، والنص وكل ما يخصّه (الوقت،
/// التاريخ، المدينة) بلوك واحد متماسك بياخد ارتفاعه من محتواه.
class PrayerShareCard extends StatelessWidget {
  const PrayerShareCard({
    super.key,
    required this.prayerName,
    required this.prayerTime,
    required this.hijriDate,
    required this.cityName,
    this.width = 1080,
  });

  final String prayerName;
  final String prayerTime;
  final String hijriDate;
  final String cityName;
  final double width;

  double get _height => width * 1.25;

  @override
  Widget build(BuildContext context) {
    final double pad = width * 0.07;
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
              // وهج ذهبي خفيف من فوق — عمق للكارت من غير صور.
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
              // إطار ذهبي رفيع جوّه الكارت.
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
                  vertical: pad * 0.95,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _header(),
                    Expanded(child: _block()),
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
          'مواقيت الصلاة',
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

  /// البلوك الأساسي: كل حاجة عن الصلاة في عمود واحد، بيتوسّط المساحة
  /// وبيتصغّر بشوية لو النص طويل — بدل ما يتقص أو يطلع بره الكارت.
  Widget _block() {
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: width - width * 0.14,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              _ruleWithLabel(),
              SizedBox(height: width * 0.045),
              Text(
                prayerName,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: width * 0.115,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFF7F2E4),
                  height: 1.15,
                ),
              ),
              SizedBox(height: width * 0.012),
              Text(
                prayerTime,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: TextStyle(
                  // Amiri: نفس شكل أرقام الوقت في باقي التطبيق.
                  fontFamily: 'Amiri',
                  fontSize: width * 0.155,
                  fontWeight: FontWeight.w700,
                  color: Brand.goldBright,
                  height: 1.1,
                ),
              ),
              SizedBox(height: width * 0.045),
              _diamondRule(),
              SizedBox(height: width * 0.04),
              Text(
                hijriDate,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: width * 0.032,
                  color: Brand.gold.withValues(alpha: 0.9),
                  height: 1.5,
                ),
              ),
              SizedBox(height: width * 0.014),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    Icons.place_rounded,
                    size: width * 0.028,
                    color: Colors.white54,
                  ),
                  SizedBox(width: width * 0.008),
                  Flexible(
                    child: Text(
                      cityName,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: width * 0.03,
                        color: const Color(0xFFEDE7D8),
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ruleWithLabel() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Container(
          width: width * 0.06,
          height: width * 0.0018,
          color: Brand.gold.withValues(alpha: 0.55),
        ),
        SizedBox(width: width * 0.014),
        Text(
          S.prayerCardNext,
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
          width: width * 0.06,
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
          S.prayerCardFooter,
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
