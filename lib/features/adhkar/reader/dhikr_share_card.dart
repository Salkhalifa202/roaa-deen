import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:material_ui/material_ui.dart';

import '../../../core/brand.dart';
import '../../../data/models.dart';

/// كارت المشاركة الذهبي: بيتبني كويدجت حقيقي، وبيتصوّر PNG من نفس الشجرة
/// اللي المستخدم شايفها — مش رسم منفصل.
class DhikrShareCard extends StatelessWidget {
  const DhikrShareCard({
    super.key,
    required this.dhikr,
    required this.categoryTitle,
    this.width = 1080,
  });

  final Dhikr dhikr;
  final String categoryTitle;
  final double width;

  @override
  Widget build(BuildContext context) {
    final height = width * 1.25;
    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFF15130E), Brand.ink],
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(width * 0.075),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Image.asset(Brand.markAsset, width: width * 0.085),
                  SizedBox(width: width * 0.03),
                  Text(
                    Brand.appNameAr,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: width * 0.045,
                      fontWeight: FontWeight.w700,
                      color: Brand.goldBright,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: width * 0.025,
                      vertical: width * 0.008,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Brand.gold.withValues(alpha: 0.5),
                      ),
                      borderRadius: BorderRadius.circular(width),
                    ),
                    child: Text(
                      categoryTitle,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: width * 0.026,
                        color: Brand.gold.withValues(alpha: 0.9),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: width * 0.05),
              Container(height: 1, color: Brand.gold.withValues(alpha: 0.25)),
              SizedBox(height: width * 0.06),
              // النص ومصدره بلوك واحد بياخد ارتفاعه من النص نفسه،
              // ومتوسّط في المساحة بين الهيدر والفوتر — فالنص القصير
              // يقف جنب سطره بدل ما يسيب فراغ، والطويل يملأ الكارت.
              Expanded(
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    return Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SizedBox(
                          width: constraints.maxWidth,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Text(
                                dhikr.text,
                                textDirection: TextDirection.rtl,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Amiri',
                                  fontSize: width * _textScale(dhikr.text),
                                  height: 2.0,
                                  color: const Color(0xFFF6F1E3),
                                ),
                              ),
                              if (dhikr.sourceLabel != null) ...<Widget>[
                                SizedBox(height: width * 0.035),
                                Text(
                                  dhikr.sourceLabel!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: width * 0.024,
                                    color: Brand.gold.withValues(alpha: 0.75),
                                    height: 1.6,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: width * 0.04),
              Text(
                '${Brand.youtubeHandle} · ${Brand.packageId}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: width * 0.02,
                  color: Colors.white24,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// حجم خط النص بيتناسب مع طوله: الذكر القصير بحجمه الطبيعي،
  /// والطويل بيكبر حجمه أقل شوية عشان يملأ الكارت من غير ما يتصغّر
  /// لدرجة مش مقروءة.
  static double _textScale(String text) {
    final int n = text.length;
    if (n <= 220) return 0.062;
    if (n <= 420) return 0.054;
    if (n <= 700) return 0.046;
    if (n <= 1100) return 0.040;
    return 0.034;
  }
}

/// يحوّل ويدجت لصورة PNG بجودة 3x.
Future<Uint8List> captureWidget(GlobalKey key, {double pixelRatio = 1}) async {
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: pixelRatio);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}
