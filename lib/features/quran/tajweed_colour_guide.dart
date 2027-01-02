import 'package:material_ui/material_ui.dart';

/// دليل ألوان التجويد: معاينة حقيقية لصفحة من المصحف بالألوان اللي بيشوفها
/// القارئ، وتحتها المفتاح.
///
/// الألوان **مقيسة من صفحاتنا نفسها** (وسيط كل عنقود لوني على صفحة ٣، أكثف
/// صفحة نص) مش من لوحة مفترضة: المفتاح لازم يطابق اللي على الصفحة.
Future<void> showTajweedColourGuide(
  BuildContext context, {
  ImageProvider? preview,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFFFBF7E6),
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (BuildContext context) => _ColourGuide(preview: preview),
  );
}

/// صف واحد في المفتاح: لون، واسم الحكم.
///
/// [rule] فاضي = اللون مستخدم في الصفحة ومفيش مصدر بيسمّيه. الصف بيتعرض
/// بلونه من غير اسم بدل ما نخترع اسم — في مصحف، الاسم الغلط بيعلّم حاجة
/// غلط، وده أسوأ من سطر فاضي.
class TajweedLegendRow {
  const TajweedLegendRow(this.colour, this.rule, {this.note});
  final Color colour;
  final String? rule;
  final String? note;

  bool get named => rule != null && rule!.isNotEmpty;
}

/// ألوان الصفحة المطبوعة، من لوحة خط QPC V4 نفسه (CPAL palette 0 في
/// `assets/quran/qcf/p001.ttf`) — نفس الخط اللي صفحات المصحف مرسومة بيه.
///
/// الأسماء من مصادر منشورة (QUL/Tarteel V4)، والمدّات الأربعة اتأكدت من
/// الصفحة نفسها: `#B50000` بيظهر في سطر واحد بس على الفاتحة — سطر الآية
/// الوحيدة اللي فيها مدّ ٦ حركات — و`#FF7B00` بيظهر في كل سطر فيه مدّ
/// منفصل، و`#CE9E00` في سطور المدّ الطبيعي.
const List<TajweedLegendRow> kTajweedLegend = <TajweedLegendRow>[
  TajweedLegendRow(Color(0xFFB50000), 'مدّ لازم (٦ حركات)'),
  TajweedLegendRow(Color(0xFFF40000), 'مدّ واجب متصل'),
  TajweedLegendRow(Color(0xFFFF7B00), 'مدّ جائز منفصل (٢ أو ٤ أو ٦)'),
  TajweedLegendRow(Color(0xFFCE9E00), 'مدّ طبيعي (حركتان)'),
  TajweedLegendRow(Color(0xFF09B000), 'غُنّة'),
  TajweedLegendRow(Color(0xFF2FADFF), 'قلقلة'),
  TajweedLegendRow(Color(0xFF3F48E6), 'تفخيم'),
  TajweedLegendRow(Color(0xFFA5A5A5), 'حرف لا يُنطق'),
  // رمادي تاني مستخدم على الصفحات ومفيش مصدر بيسمّيه.
  TajweedLegendRow(Color(0xFF9FA5A5), null, note: 'بلا اسم في المصادر'),
];

/// ألوان زخرفة الصفحة، مش أحكام: تظهر بعدد آيات الصفحة بالظبط (٧ ألوان
/// ٧ مرات على الفاتحة) وبتتحط على وردية رقم الآية. بنقولها للقارئ عشان
/// ما يدوّرش على حكم مالوش وجود، مش عشان نسمّي حكم.
const List<TajweedLegendRow> kTajweedOrnamentRows = <TajweedLegendRow>[
  TajweedLegendRow(Color(0xFFA3A5A5), 'زخرفة رقم الآية'),
  TajweedLegendRow(Color(0xFF2CA4AB), 'زخرفة رقم الآية'),
  TajweedLegendRow(Color(0xFFFF0080), 'زخرفة رقم الآية'),
  TajweedLegendRow(Color(0xFFD8E9D8), 'زخرفة رقم الآية'),
];

Widget _legendRow(TajweedLegendRow row, {bool dim = false}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: <Widget>[
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: row.colour,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: const Color(0xFFE6DCC2)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            row.named ? row.rule! : (row.note ?? 'بلا اسم في المصادر'),
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13,
              color: dim ? const Color(0xFF7A6E5A) : const Color(0xFF2A2118),
              fontStyle: row.named ? FontStyle.normal : FontStyle.italic,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ],
    ),
  );
}

class _ColourGuide extends StatelessWidget {
  const _ColourGuide({this.preview});

  /// صورة المعاينة: صفحة حقيقية من المصحف. الاختبارات بتمرّر الصورة من
  /// الملف مباشرة عشان اللقطة تطلع بالصفحة مش بيضا.
  final ImageProvider? preview;

  static const Color kGreen = Color(0xFF14442F);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          // المفتاح كامل (١٤ سطر) ما بيسعش على شاشة صغيرة: بيتحرّك بدل ما
          // يتقص. القص كان بيخفي آخر الأحكام من غير ما حد ياخد باله.
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: kGreen.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const Text(
                'دليل وفائد ألوان التجويد',
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: kGreen,
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(height: 10),
              // معاينة حقيقية: نفس الصفحة اللي بيقراها، بألوانها — بنفس
              // كارت وبوردر الكروت التانية، وآخر السطر بيهدى بتدريج بدل ما
              // يتقطع نصّه.
              Container(
                height: 150,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFFFF),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE6DCC2)),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    Image(
                      image: preview ??
                          const AssetImage('assets/quran-pages-sample/p003.webp'),
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, -0.25),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 40,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: <Color>[
                              const Color(0x00FBF7E6),
                              const Color(0xFFFBF7E6),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // المفتاح كامل: كل لون على الصفحة له سطر. اللي بلا اسم بيتعرض
              // بلونه ونقطة بدل الاسم، مش بيتشال — القارئ لازم يلاقي أي لون
              // شايفه، ولو مش عارفين اسمه بنقول ده.
              for (final TajweedLegendRow row in kTajweedLegend)
                _legendRow(row),
              const SizedBox(height: 6),
              const Text(
                'ألوان الزخرفة (ليست أحكامًا)',
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 11,
                  color: Color(0xFF7A6E5A),
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(height: 4),
              for (final TajweedLegendRow row in kTajweedOrnamentRows)
                _legendRow(row, dim: true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
