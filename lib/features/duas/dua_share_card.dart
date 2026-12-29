import 'package:material_ui/material_ui.dart';

import '../../core/brand.dart';
import '../../core/strings.dart';
import '../daily/daily_content.dart';

/// كارت مشاركة دعاء — ١٠٨٠×١٣٥٠. واحد للآية وواحد للحديث، وكل واحد
/// بمرجعه: السورة والآية، أو المجموعة والطبعة والجزء والصفحة والرقم.
class DuaShareCard extends StatelessWidget {
  const DuaShareCard({
    super.key,
    this.verse,
    this.hadith,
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
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            _label(
                              verse != null
                                  ? S.duasQuranTab
                                  : S.duasSunnahTab,
                            ),
                            SizedBox(height: width * 0.045),
                            if (verse != null) _verseBlock(verse!),
                            if (hadith != null) _hadithBlock(hadith!),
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
          S.duasTitle,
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

  Widget _verseBlock(DailyVerse v) {
    return Column(
      children: <Widget>[
        FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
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
        SizedBox(height: width * 0.02),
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
      children: <Widget>[
        FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: width - width * 0.10,
            child: Text(
              h.matn,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: width * 0.042,
                height: 1.9,
                color: const Color(0xFFEDE7D8),
              ),
            ),
          ),
        ),
        SizedBox(height: width * 0.02),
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
