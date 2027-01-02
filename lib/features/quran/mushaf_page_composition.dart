// تركيب صفحة المصحف: ورقة واحدة فيها الترويسة، شريط السورة، كتلة الآيات،
// وكارتوشة رقم الصفحة — كلهم بإحداثيات مقيسة من صفحة المستخدم المطبوعة على
// إطار ١٠٨٠×٢٤٠٠.
//
// الأرقام دي مدخلات مش أرقام محفورة في التصميم: أي صفحة تانية بتستخدم نفس
// الهيكل وبتغيّر بس موضع الشريط وعدد السطور.
import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import 'mushaf_ayah_overlay.dart';
import 'mushaf_layout.dart';
import 'mushaf_ready_page.dart';
import 'qcf_line_ayahs.dart';
import 'qcf_line.dart';

/// إحداثيات الصفحة على إطارها الثابت.
///
/// **الإطار مقاس مرة واحدة ومش بيتغيّر مع مقاس الشاشة**: الصفحة بتترسم على
/// ١٠٨٠×٢٣٠٧ وبعدين بتتصغّر كوحدة واحدة بـFittedBox. أي إحداثي هنا هو
/// رقم مقيس من صفحة المستخدم المطبوعة، ومفيش أي واحد فيهم بيتحسب من
/// `MediaQuery`. لو حد غيّر ده لقياسات نسبية، كل الأرقام اللي اتقاست في
/// ٢ يناير هتبوظ من غير ما حد ياخد باله.
///
/// **الميل ١٣٨ مش ١٤٣**: ١٤٣ كان على إطار ٢٤٠٠ اللي فيه شريط حالة ٩٣ بكسل
/// فوق الصفحة. صفحة المستخدم نفسها ٢٣٠٧، وعليها الميل ١٣٨ — وهو اللي
/// بيخلي أول سطر على ٨٤٠ وآخر سطر على ١٧٤٨ زي عنده.
class MushafPageGeometry {
  const MushafPageGeometry({
    this.pageWidth = 1080,
    this.pageHeight = 2307,
    this.headTop = 42,
    this.headHeight = 46,
    this.bandTop = 565,
    this.bandHeight = 131,
    this.bandSideInset = 24,
    this.blockTop = 869,
    this.pitch = 138,
    this.blockWidth = 830,
    this.cartoucheTop = 2213,
    this.cartoucheWidth = 218,
    this.cartoucheRightInset = 56,
  });

  final double pageWidth;
  final double pageHeight;
  final double headTop;
  final double headHeight;
  final double bandTop;
  final double bandHeight;
  final double bandSideInset;
  final double blockTop;
  final double pitch;
  final double blockWidth;
  final double cartoucheTop;
  final double cartoucheWidth;

  /// الكارتوشة على حرف الصفحة اليمين زي المطبوعة، مش في النص.
  final double cartoucheRightInset;

  Rect get bandBox => Rect.fromLTWH(
        bandSideInset,
        bandTop,
        pageWidth - bandSideInset * 2,
        bandHeight,
      );

  Rect get cartoucheBox => Rect.fromLTWH(
        (pageWidth - cartoucheWidth) / 2,
        cartoucheTop,
        cartoucheWidth,
        pageHeight - cartoucheTop - 20,
      );
}

/// الصفحة كاملة. [block] هو كتلة الآيات (خط QCF أو أي رسم تاني)، وبتتحط
/// على أول إحداثي في [MushafPageGeometry.blockTop].
class MushafPageComposition extends StatelessWidget {
  const MushafPageComposition({
    super.key,
    required this.pageNumber,
    required this.block,
    this.juzLabel,
    this.surahLabel,
    this.band,
    this.geometry = const MushafPageGeometry(),
    this.paper = const Color(0xFFFFFFFF),
  });

  final int pageNumber;

  /// كتلة الآيات بارتفاع محسوب من عدد السطور.
  final Widget block;
  final String? juzLabel;
  final String? surahLabel;

  /// شريط السورة: الصورة المطبوعة أو أي ويدجت بنفس المقاس.
  final Widget? band;
  final MushafPageGeometry geometry;
  final Color paper;

  @override
  Widget build(BuildContext context) {
    final MushafPageGeometry g = geometry;
    return SizedBox(
      width: g.pageWidth,
      height: g.pageHeight,
      child: ColoredBox(
        color: paper,
        child: Stack(
          children: <Widget>[
            if (juzLabel != null || surahLabel != null)
              Positioned(
                top: g.headTop,
                left: g.bandSideInset,
                right: g.bandSideInset,
                height: g.headHeight,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    if (juzLabel != null)
                      Text(
                        juzLabel!,
                        style: const TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 34,
                          height: 1.0,
                          color: Color(0xFF1B1B1B),
                          decoration: TextDecoration.none,
                        ),
                      ),
                    const Spacer(),
                    if (surahLabel != null)
                      Text(
                        surahLabel!,
                        style: const TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 34,
                          height: 1.0,
                          color: Color(0xFF1B1B1B),
                          decoration: TextDecoration.none,
                        ),
                      ),
                  ],
                ),
              ),
            if (band != null)
              Positioned.fromRect(rect: g.bandBox, child: band!),
            Positioned(
              top: g.blockTop,
              left: (g.pageWidth - g.blockWidth) / 2,
              width: g.blockWidth,
              child: block,
            ),
            Positioned(
              top: g.cartoucheTop,
              right: g.cartoucheRightInset,
              child: PageCartouche(
                number: pageNumber,
                width: g.cartoucheWidth,
                sprigRight: pageNumber.isOdd,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// سطور صفحة بخط QCF: كل سطر نصه بالترميز اللي الخط بيستقبله.
class QcfLines extends StatelessWidget {
  const QcfLines({
    super.key,
    required this.lines,
    required this.pitch,
    this.fontFamily = 'QCF4',
    this.fontSize = 28,
    this.colour = const Color(0xFF111111),
    this.width = 830,
    this.layoutLines,
    this.playingAyah,
    this.onAyahTap,
    this.pageNumber = 0,
  });

  final List<String> lines;
  final double pitch;
  final String fontFamily;
  final double fontSize;
  final Color colour;

  /// عرض السطر المطبوع (القياس). السطر بيتوزّع عليه بالظبط.
  final double width;

  /// سطور تخطيط الصفحة المطبوعة: بيها بيتحسب مكان كل آية للمس.
  ///
  /// من غيرها الصفحة بتترسم زي ما هي، بس مفيش لمس آية — وده أحسن من لمس
  /// بيحسب على سطور مزحلقة.
  final List<MushafLine>? layoutLines;

  /// الآية اللي بتتلا دلوقتي (بتتلوّن).
  final int? playingAyah;

  /// الآية اللي اتلمست.
  final ValueChanged<MushafAyahShape?>? onAyahTap;

  /// رقم الصفحة، للاختبارات والتشخيص.
  final int pageNumber;

  TextStyle get _style => TextStyle(
        fontFamily: fontFamily,
        fontSize: fontSize,
        height: 1.0,
        color: colour,
        decoration: TextDecoration.none,
      );

  @override
  Widget build(BuildContext context) {
    final List<MushafLine>? layout = layoutLines;
    final MushafPageShapes shapes = layout == null
        ? MushafPageShapes(page: pageNumber, ayahs: const <MushafAyahShape>[])
        : QcfPageAyahs.shapes(
            page: pageNumber,
            layoutLines: layout,
            lines: lines,
            style: _style,
            measure: width,
            pitch: pitch,
          );
    return SizedBox(
      height: pitch * lines.length,
      child: Stack(
        children: <Widget>[
          for (int i = 0; i < lines.length; i++)
            Positioned(
              top: i * pitch,
              left: 0,
              right: 0,
              child: Center(
                child: QcfJustifiedLine(
                  text: lines[i],
                  measure: width,
                  style: _style,
                ),
              ),
            ),
          if (shapes.ayahs.isNotEmpty)
            Positioned(
              left: 0,
              top: 0,
              width: width,
              height: pitch * lines.length,
              child: MushafAyahOverlay(
                shapes: shapes.ayahs,
                playing: playingAyah,
                onAyahShapeTap: onAyahTap,
              ),
            ),
        ],
      ),
    );
  }
}


/// شريط السورة للصفحة المرسومة: نفس شريط الطبع (رسم مجمع الملك فهد) واسم
/// السورة من خط QUL فوقه. الصفحة المرسومة كانت بتطلع من غير شريط خالص،
/// لأن اللي بيرسمها مكانش بياخد شريط.
class SurahBandStrip extends StatelessWidget {
  const SurahBandStrip({super.key, required this.surah});

  final int surah;

  static const String baseAsset = 'assets/quran/surah_bands/base.webp';

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Image.asset(baseAsset, fit: BoxFit.fill),
        Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              String.fromCharCode(0xE000 + surah),
              textDirection: TextDirection.rtl,
              style: const TextStyle(
                fontFamily: 'SurahName',
                fontSize: 74,
                height: 1.0,
                color: Color(0xFF000000),
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// اسم السورة جوه شريطها، بخط QUL للجذب: كل اسم سورة شكل واحد على
/// U+E000 + رقم السورة. المقاس من شريط المستخدم: الاسم بيملأ الخرطوشة.
class SurahBandName extends StatelessWidget {
  const SurahBandName({
    super.key,
    required this.surah,
    this.fontSize = 110,
    this.colour = const Color(0xFF1B1B1B),
  });

  final int surah;
  final double fontSize;
  final Color colour;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        String.fromCharCode(0xE000 + surah),
        textDirection: TextDirection.rtl,
        maxLines: 1,
        style: TextStyle(
          fontFamily: 'SurahName',
          fontSize: fontSize,
          height: 1.0,
          color: colour,
          decoration: TextDecoration.none,
        ),
      ),
    );
  }
}

/// رقم الصفحة بالعربي لأي مكان بيحتاجه.
String pageNumberLabel(int page) => arabicNumber(page);
