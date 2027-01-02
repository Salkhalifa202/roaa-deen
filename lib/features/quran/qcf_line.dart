// سطر مصحف مبرَّر على قياس الطبع.
//
// النص المشفّر سلسلة نقاط كود بدون مسافات: المسافة بين الكلمات جزء من تقدم
// الحرف نفسه. على رندر بيحسب التقدم أضيق (زي جهاز المستخدم) الكلمات بتلزق
// في بعضها. الحل الصح إن السطر يتوزّع على عرض السطر المطبوع: بنقيس عرض
// كل حرف، وبنوزّع الباقي بالتساوي بين الحروف، فالسطر يملأ القياس بالظبط
// والمسافات تبقى مرئية على أي رندر.
//
// وبيطلع منه كمان صندوق كل كلمة، وده اللي محتاجه اختيار الآية باللمس.
import 'package:material_ui/material_ui.dart';

class QcfJustifiedLine extends StatelessWidget {
  const QcfJustifiedLine({
    super.key,
    required this.text,
    required this.style,
    required this.measure,
    this.maxGap = 40,
  });

  final String text;
  final TextStyle style;
  final double measure;
  final double maxGap;

  /// عرض كل نقطة كود لوحدها بخط [style].
  static List<double> advances(String text, TextStyle style) {
    return <double>[
      for (final int rune in text.runes)
        (TextPainter(
          text: TextSpan(text: String.fromCharCode(rune), style: style),
          textDirection: TextDirection.rtl,
        )..layout())
            .width,
    ];
  }

  /// مواضع الحروف على السطر من اليمين (RTL): (بداية، عرض) لكل حرف.
  static List<(double, double)> slots(String text, TextStyle style, double measure,
      {double maxGap = 40}) {
    return layout(text, style, measure, maxGap: maxGap).$1;
  }

  /// نفس [slots] ومعاها عرض السطر المرسوم فعلًا.
  ///
  /// السطر القصير بيتوسّط بعرضه الطبيعي، فحدود الحروف لوحدها مش كفاية عشان
  /// تعرف السطر بيبدأ منين جوه القياس — واللمس محتاج ده.
  static (List<(double, double)>, double) layout(
      String text, TextStyle style, double measure,
      {double maxGap = 40}) {
    final List<double> adv = advances(text, style);
    if (adv.isEmpty) return (const <(double, double)>[], 0);
    final double natural = adv.reduce((double a, double b) => a + b);
    // السطر القصير (البسملة، آخر سطر سورة) مش بيتمدّد على القياس في الطبع:
    // بيتوسّط بعرضه. بنمدّد بس السطور اللي عرضها الطبيعي قريب من القياس.
    final bool justify = natural >= measure * 0.85;
    final double span = justify ? measure : natural;
    final double gap = adv.length <= 1
        ? 0
        : ((span - natural) / (adv.length - 1)).clamp(0, maxGap).toDouble();
    final List<(double, double)> out = <(double, double)>[];
    double x = span;
    for (final double w in adv) {
      out.add((x - w, w));
      x -= w + gap;
    }
    return (out, span);
  }

  @override
  Widget build(BuildContext context) {
    final List<(double, double)> boxes = slots(text, style, measure, maxGap: maxGap);
    return SizedBox(
      height: style.fontSize! * (style.height ?? 1.0),
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          for (int i = 0; i < boxes.length; i++)
            Positioned(
              right: boxes[i].$1,
              top: 0,
              child: Text(String.fromCharCode(text.runes.elementAt(i)), style: style),
            ),
        ],
      ),
    );
  }
}
