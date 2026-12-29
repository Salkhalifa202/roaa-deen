import 'package:material_ui/material_ui.dart';

import '../../core/brand.dart';
import '../../core/strings.dart';
import '../daily/daily_content.dart';
import 'occasions_content.dart';

/// كارت تهنئة ذهبي لمناسبة — ١٠٨٠×١٣٥٠، بيتصوّر من الشجرة نفسها بمقاس
/// الإخراج من غير تكبير، زي كارت آية وحديث اليوم وكارت الصلاة.
class OccasionShareCard extends StatelessWidget {
  const OccasionShareCard({
    super.key,
    required this.occasion,
    this.width = 1080,
  });

  final Occasion occasion;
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
                        Brand.gold.withValues(alpha: 0.24),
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
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            _titleBlock(),
                            SizedBox(height: width * 0.042),
                            _diamondRule(),
                            SizedBox(height: width * 0.038),
                            _verseBlock(occasion.verse),
                            SizedBox(height: width * 0.038),
                            _hadithBlock(occasion.hadith),
                          ],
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
          S.occasionsTitle,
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

  Widget _titleBlock() {
    return Column(
      children: <Widget>[
        Text(
          occasion.kicker,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: width * 0.026,
            color: Brand.gold.withValues(alpha: 0.8),
            letterSpacing: 0.6,
          ),
        ),
        SizedBox(height: width * 0.012),
        Text(
          occasion.title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: width * 0.075,
            fontWeight: FontWeight.w700,
            color: Brand.goldBright,
            height: 1.25,
          ),
        ),
      ],
    );
  }

  Widget _verseBlock(DailyVerse v) {
    return Column(
      children: <Widget>[
        FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            // عرض أوسع وخط أصغر شوية: ٩٧ حرف زي «قل بفضل الله» كان بيطلع
            // سطر تاني بكلمة واحدة، وده اللي بيتشاف أول حاجة في الكارت.
            width: width - width * 0.10,
            child: Text(
              v.text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'AmiriQuran',
                fontSize: width * 0.044,
                height: 2.0,
                color: const Color(0xFFF7F2E4),
              ),
            ),
          ),
        ),
        SizedBox(height: width * 0.014),
        Text(
          v.reference,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: width * 0.024,
            color: Brand.gold.withValues(alpha: 0.9),
          ),
        ),
      ],
    );
  }

  Widget _hadithBlock(DailyHadith h) {
    return Column(
      children: <Widget>[
        FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: width - width * 0.144,
            child: Text(
              h.matn,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: width * 0.04,
                height: 1.9,
                color: const Color(0xFFEDE7D8),
              ),
            ),
          ),
        ),
        SizedBox(height: width * 0.014),
        Text(
          h.reference,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: width * 0.024,
            color: Colors.white60,
            height: 1.5,
          ),
        ),
        if (occasion.note.isNotEmpty) ...<Widget>[
          SizedBox(height: width * 0.026),
          Text(
            occasion.note,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: width * 0.02,
              color: Colors.white38,
              height: 1.6,
            ),
          ),
        ],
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
