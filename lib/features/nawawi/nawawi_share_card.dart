import 'package:material_ui/material_ui.dart';

import '../../core/brand.dart';
import '../../core/strings.dart';
import 'nawawi_content.dart';
import 'nawawi_format.dart';

/// كارت مشاركة حديث من الأربعين النووية — ١٠٨٠×١٣٥٠.
///
/// الكارت بيحمل: رقم الحديث، متنه مشكولًا كما في الصفحة، مراجعه بأرقامها
/// وطبعاتها، وسطر من شرح ابن عثيمين منسوبًا له بصفحته. الحديث اللي بره
/// الصحيحين بيتكتب عليه إنه بره، واللي تخريجه غير محسوم بيتكتب عليه كلام
/// النووي نفسه مع التصريح.
class NawawiShareCard extends StatelessWidget {
  const NawawiShareCard({super.key, required this.hadith, this.width = 1080});

  final NawawiHadith hadith;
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
                    SizedBox(height: width * 0.05),
                    _label(S.nawawiHadithLabel(nawawiOrdinal(hadith.n))),
                    SizedBox(height: width * 0.035),
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            _matnBlock(),
                            SizedBox(height: width * 0.03),
                            _referenceBlock(),
                            if (hadith.note.isNotEmpty) ...<Widget>[
                              SizedBox(height: width * 0.022),
                              Text(
                                hadith.note,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: width * 0.019,
                                  height: 1.6,
                                  color: Brand.gold.withValues(alpha: 0.8),
                                ),
                              ),
                            ],
                            if (hadith.sharh.isNotEmpty) ...<Widget>[
                              SizedBox(height: width * 0.035),
                              _sharhBlock(),
                            ],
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
          S.nawawiTitle,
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

  Widget _matnBlock() {
    if (hadith.matn.isEmpty) return const SizedBox.shrink();
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: width - width * 0.10,
        child: Text(
          hadith.matn,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: width * 0.040,
            height: 1.9,
            color: const Color(0xFFF7F2E4),
          ),
        ),
      ),
    );
  }

  Widget _referenceBlock() {
    return Column(
      children: <Widget>[
        Text(
          hadith.referenceLine,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: width * 0.026,
            fontWeight: FontWeight.w600,
            color: Brand.gold.withValues(alpha: 0.92),
          ),
        ),
        if (hadith.editionLine.isNotEmpty) ...<Widget>[
          SizedBox(height: width * 0.012),
          Text(
            hadith.editionLine,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: width * 0.019,
              height: 1.5,
              color: Colors.white54,
            ),
          ),
        ],
        if (!hadith.inTwoSahihs) ...<Widget>[
          SizedBox(height: width * 0.012),
          Text(
            S.nawawiOutsideSahihayn,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: width * 0.019,
              color: Brand.gold.withValues(alpha: 0.75),
            ),
          ),
        ],
      ],
    );
  }

  Widget _sharhBlock() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.03,
        vertical: width * 0.024,
      ),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Brand.gold.withValues(alpha: 0.22)),
        ),
      ),
      child: Column(
        children: <Widget>[
          Text(
            hadith.sharh,
            textAlign: TextAlign.center,
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: width * 0.021,
              height: 1.75,
              color: const Color(0xFFDDD6C6),
            ),
          ),
          SizedBox(height: width * 0.012),
          Text(
            hadith.sharhSource,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: width * 0.017,
              color: Colors.white38,
              height: 1.4,
            ),
          ),
        ],
      ),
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
