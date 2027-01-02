import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// نص فيه علامة «ﷺ» (U+FDFA) بيتعرض صح.
///
/// السبب: خط الواجهة (Cairo) مفيهوش الرمز، فكان بيطلع مربع فاضي. وAmiri شايله
/// لكن بيرسمه أصغر من النص حواليه. فبنقسّم النص عند الرمز ونرسمه لوحده بخط
/// Amiri وبحجم أكبر شوية، عشان يبان بنفس وزن السطر — والنص العادي بيفضل
/// بخط الواجهة زي ما هو.
class MarkedText extends StatelessWidget {
  const MarkedText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.textDirection,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final int? maxLines;
  final TextOverflow? overflow;

  /// العلامة اللي بنعاملها معاملة خاصة.
  static const String mark = '\uFDFA';

  /// معامل الحجم: الرمز في Amiri بيطلع أصغر من حروف Cairo بنفس الحجم.
  static const double markScale = 1.4;

  @override
  Widget build(BuildContext context) {
    final TextStyle base = style ?? DefaultTextStyle.of(context).style;
    return Text.rich(
      TextSpan(style: base, children: markedSpans(text, base)),
      textAlign: textAlign,
      textDirection: textDirection,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}

/// تقسيم النص عند العلامة: كل جزء عادي بيفضل بنفس الستايل، والعلامة بتاخد
/// خط النصوص وحجم أكبر.
List<InlineSpan> markedSpans(String text, TextStyle base) {
  if (!text.contains(MarkedText.mark)) {
    return <InlineSpan>[TextSpan(text: text)];
  }
  final double size = base.fontSize ?? 14;
  final List<String> parts = text.split(MarkedText.mark);
  final List<InlineSpan> out = <InlineSpan>[];
  for (int i = 0; i < parts.length; i++) {
    if (parts[i].isNotEmpty) out.add(TextSpan(text: parts[i]));
    if (i != parts.length - 1) {
      out.add(
        TextSpan(
          text: MarkedText.mark,
          style: base.copyWith(
            fontFamily: AppTheme.textFont,
            fontSize: size * MarkedText.markScale,
            height: 1,
          ),
        ),
      );
    }
  }
  return out;
}
