import 'package:flutter/widgets.dart';

import 'mushaf_layout.dart';

/// صفحة مصحف مرسومة من التخطيط، مش من صورة: السطور بتتحط على ميل ثابت
/// بنختاره إحنا، فالمسافة بين السطور بقت رقمنا بدل ما تكون محبوسة في صورة.
///
/// المقاسات كلها من مرجع المستخدم مقيسة على إطار ١٠٨٠×٢٤٠٠:
/// أول سطر حبره على ٨٧٦، الميل ١٤٣، ارتفاع الحبر ٩١٫٥، أعرض سطر ٨٣٠.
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
  });

  final MushafPage page;
  final double width;
  final double firstLineTop;
  final double pitch;
  final double maxLineWidth;
  final double fontSize;
  final String fontFamily;
  final Color colour;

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
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxLineWidth),
                  child: Text(
                    _lineText(lines[i]),
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: fontSize,
                      height: 1.0,
                      color: colour,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  static String _lineText(MushafLine line) =>
      line.words.map((MushafWord w) => w.text).join(' ');
}
