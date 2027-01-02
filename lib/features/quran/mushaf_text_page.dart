import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'mushaf_layout.dart';

/// صفحة مصحف مرسومة من التخطيط، مش من صورة: السطور بتتحط على ميل ثابت
/// بنختاره إحنا، فالمسافة بين السطور بقت رقمنا بدل ما تكون محبوسة في صورة.
///
/// المقاسات كلها من مرجع المستخدم مقيسة على إطار ١٠٨٠×٢٤٠٠:
/// أول سطر حبره على ٨٧٦، الميل ١٤٣، ارتفاع الحبر ٩١٫٥، أعرض سطر ٨٣٠.
///
/// الأرقام دي بالفزيکال. الودجت بيتحوّل لوجیکال بقسمة devicePixelRatio
/// (٢٫٧٥) في [MushafTextPage.fromPhysical].
class MushafTextPage extends StatelessWidget {
  const MushafTextPage({
    super.key,
    required this.page,
    required this.width,
    this.firstLineTop = 876,
    this.pitch = 143,
    this.maxLineWidth = 830,
    this.fontSize = 46,
    this.fontFamily = 'AmiriQuran',
    this.colour = const Color(0xFF111111),
    this.ayahFontFamily = 'Amiri',
    this.ayahFontSize = 11,
    this.rosetteWidth = 21,
    this.rosetteHeight = 30.5,
    this.wordSpacing = 0,
    this.basmallahScale = 0.9,
    this.justify = false,
  });

  /// نفس المقاسات لكن بأرقام فيزيائية على إطار ١٠٨٠×٢٤٠٠، زي ما اتقاست
  /// من مرجع المستخدم.
  factory MushafTextPage.fromPhysical({
    Key? key,
    required MushafPage page,
    required double width,
    double devicePixelRatio = 2.75,
    double firstLineTop = 876,
    double pitch = 143,
    double maxLineWidth = 830,
    double fontSize = 24.8,
    String fontFamily = 'DigitalKhatt2',
    Color colour = const Color(0xFF111111),
    double wordSpacing = 0,
    double basmallahScale = 0.9,
    bool justify = false,
  }) {
    return MushafTextPage(
      key: key,
      page: page,
      width: width,
      firstLineTop: firstLineTop / devicePixelRatio,
      pitch: pitch / devicePixelRatio,
      maxLineWidth: maxLineWidth / devicePixelRatio,
      fontSize: fontSize,
      fontFamily: fontFamily,
      colour: colour,
      rosetteWidth: 57 / devicePixelRatio,
      rosetteHeight: 84 / devicePixelRatio,
      wordSpacing: wordSpacing / devicePixelRatio,
      basmallahScale: basmallahScale,
      justify: justify,
    );
  }

  final MushafPage page;
  final double width;
  final double firstLineTop;
  final double pitch;
  final double maxLineWidth;
  final double fontSize;
  final String fontFamily;
  final Color colour;
  final String ayahFontFamily;
  final double ayahFontSize;

  /// عرض وردة رقم الآية، ومعاها البتلات فوق وتحت.
  final double rosetteWidth;
  final double rosetteHeight;

  /// مسافة موحّدة بين الكلمات، مش تمديد حروف ولا تبرير سطر بسطر.
  final double wordSpacing;

  /// البسملة أصغر من باقي الصفحة بحوالي ١٠٪ في المطبوع اللي بنقلده.
  final double basmallahScale;

  /// تبرير السطور على عرض الصفحة. مقفول: الصفحة اللي اتقارنت بمطبوعه
  /// كانت موسّطة بعرضها الطبيعي، والتبرير بيفتح فراغات مش في مطبوعه.
  final bool justify;

  @override
  Widget build(BuildContext context) {
    final List<MushafLine> lines = <MushafLine>[
      for (final MushafLine line in page.lines)
        if (!line.isSurahName) line,
    ];
    return SizedBox(
      width: width,
      height: firstLineTop + pitch * lines.length + pitch,
      child: Stack(
        children: <Widget>[
          for (int i = 0; i < lines.length; i++)
            Positioned(
              top: firstLineTop + i * pitch,
              left: 0,
              right: 0,
              child: Center(child: _lineWidget(lines[i], i)),
            ),
        ],
      ),
    );
  }

  /// سطر واحد. السطر اللي آخره مش نهاية آية بيتبرّر على عرض الصفحة بتوزيع
  /// الزيادة على مسافات الكلمات — زي المطبوع، مش تمديد حروف. السطر اللي
  /// بينتهي بعلامة آية بيتوسّط بعرضه الطبيعي لأنه نهاية وحدة.
  Widget _lineWidget(MushafLine line, int index) {
    final bool basmallah = line.isBasmallah || (page.number == 1 && index == 0);
    final double size = basmallah ? fontSize * basmallahScale : fontSize;
    final bool endsAyah = line.words.isNotEmpty && line.words.last.ayah != null;

    double spacing = 0;
    if (justify && !endsAyah && line.words.length > 1) {
      final TextPainter measure = TextPainter(
        text: _spanFor(line, size, 0),
        textDirection: TextDirection.rtl,
      )..setPlaceholderDimensions(<PlaceholderDimensions>[
          for (int i = 0; i < _rosetteCount(line); i++)
            PlaceholderDimensions(
              size: Size(rosetteWidth, rosetteHeight),
              alignment: PlaceholderAlignment.middle,
            ),
        ]);
      measure.layout();
      final double extra = maxLineWidth - measure.width;
      if (extra > 0) spacing = extra / (line.words.length - 1);
    }

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxLineWidth),
      child: Text.rich(
        _spanFor(line, size, spacing),
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
        maxLines: 1,
        softWrap: false,
      ),
    );
  }

  int _rosetteCount(MushafLine line) =>
      line.words.where((MushafWord w) => w.ayah != null).length;

  InlineSpan _spanFor(MushafLine line, double size, double spacing) {
    final List<InlineSpan> out = <InlineSpan>[];
    for (int i = 0; i < line.words.length; i++) {
      final MushafWord w = line.words[i];
      if (i > 0) out.add(const TextSpan(text: ' '));
      out.add(TextSpan(text: w.text));
      final int? ayah = w.ayah;
      if (ayah != null) {
        out.add(WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: AyahRosette(
            number: ayah,
            width: rosetteWidth,
            height: rosetteHeight,
            fontFamily: ayahFontFamily,
            fontSize: ayahFontSize,
          ),
        ));
      }
    }
    return TextSpan(
      children: out,
      style: TextStyle(
        fontFamily: fontFamily,
        fontSize: size,
        height: math.max(1.0, rosetteHeight / size),
        decoration: TextDecoration.none,
        color: colour,
        wordSpacing: spacing,
      ),
    );
  }

  static String lineText(MushafLine line) =>
      line.words.map((MushafWord w) => w.text).join(' ');
}

/// وردة رقم الآية: بيضة بحد رفيع، حقل أخضر فاتح، بتلة وردية فوق وتحت،
/// والرقم في النص. مقاساتها من صفحة المستخدم المطبوعة (٥٧×٧٠ للبيضة،
/// ٨٤ بالبتلات، على عرض ١٠٨٠).
class AyahRosette extends StatelessWidget {
  const AyahRosette({
    super.key,
    required this.number,
    required this.width,
    required this.height,
    this.fontFamily = 'Amiri',
    this.fontSize = 11,
  });

  final int number;
  final double width;
  final double height;
  final String fontFamily;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _RosettePainter(),
        child: Align(
          alignment: const Alignment(0, 0.06),
          child: Text(
            _arabicDigits(number),
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontFamily: fontFamily,
              fontSize: fontSize,
              height: 1.0,
              color: const Color(0xFF2F3A2B),
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ),
    );
  }

  static String _arabicDigits(int n) {
    const String digits = '٠١٢٣٤٥٦٧٨٩';
    return n
        .toString()
        .split('')
        .map((String c) => digits[int.parse(c)])
        .join();
  }
}

class _RosettePainter extends CustomPainter {
  static const Color _field = Color(0xFFE9F0DC);
  static const Color _rim = Color(0xFF3D4A36);
  static const Color _petal = Color(0xFFD98BA8);
  static const Color _petalCore = Color(0xFF7E9A6B);

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    // البيضة بتاخد ٧٠ من ٨٤، والباقي بتلات فوق وتحت.
    final double petalH = h * (7 / 84);
    final Rect body = Rect.fromLTWH(0, petalH, w, h - petalH * 2);
    final Rect inner = body.deflate(w * 0.055);

    final Paint field = Paint()..color = _field;
    final Paint rim = Paint()
      ..color = _rim
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.8, w * 0.055);

    canvas.drawOval(body, field);
    canvas.drawOval(body, rim);
    canvas.drawOval(inner, rim..strokeWidth = math.max(0.6, w * 0.03));

    // بتلات: واحدة فوق وواحدة تحت، مجموعتين صغيرتين.
    _petalCluster(canvas, Offset(w / 2, petalH * 0.55), w * 0.30, petalH * 0.55);
    _petalCluster(
        canvas, Offset(w / 2, h - petalH * 0.55), w * 0.30, petalH * 0.55);
  }

  void _petalCluster(Canvas canvas, Offset c, double rx, double ry) {
    final Paint p = Paint()..color = _petal;
    for (final double dx in <double>[-0.8, 0, 0.8]) {
      canvas.drawOval(
        Rect.fromCenter(
            center: Offset(c.dx + dx * rx, c.dy), width: rx * 1.1, height: ry * 2),
        p,
      );
    }
    canvas.drawCircle(Offset(c.dx, c.dy), rx * 0.45,
        Paint()..color = _petalCore);
  }

  @override
  bool shouldRepaint(_RosettePainter oldDelegate) => false;
}
