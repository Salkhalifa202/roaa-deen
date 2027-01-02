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

/// صف واحد في المفتاح: لون + اسم الحكم.
class TajweedLegendRow {
  const TajweedLegendRow(this.colour, this.rule);
  final Color colour;
  final String rule;
}

/// الألوان المقيسة من صفحة ٣ (وسيط كل عنقود).
const List<TajweedLegendRow> kTajweedLegend = <TajweedLegendRow>[
  TajweedLegendRow(Color(0xFFDC2924), 'مدّ لازم'),
  TajweedLegendRow(Color(0xFFED872F), 'مدّ واجب ٤ أو ٥ حركات، ومدّ جائز'),
  TajweedLegendRow(Color(0xFF2AAA23), 'إخفاء وإدغام وإقلاب وإظهار'),
  TajweedLegendRow(Color(0xFF4A50CC), 'تفخيم'),
];

class _ColourGuide extends StatelessWidget {
  const _ColourGuide({this.preview});

  /// صورة المعاينة: صفحة حقيقية من المصحف. الاختبارات بتمرّر الصورة من
  /// الملف مباشرة عشان اللقطة تطلع بالصفحة مش بيضا.
  final ImageProvider? preview;

  static const Color kGreen = Color(0xFF14442F);
  static const Color kInk = Color(0xFF2A2118);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        top: false,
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
              for (final TajweedLegendRow row in kTajweedLegend)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: row.colour,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          row.rule,
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 13,
                            color: kInk,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
