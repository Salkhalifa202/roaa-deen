// «دليل وقواعد ألوان التجويد» — شاشة مستقلة بترتيب مفتاح دار المعرفة.
//
// المفتاح منقوش من مصحف التجويد (دار المعرفة) كما في شاشة المستخدم: ثمانية
// مداخل، لون لكل حكم. ترتيب الصفوف هو ترتيب مفتاحهم، مش ترتيبنا.
import 'package:material_ui/material_ui.dart';

import 'mushaf_style.dart';

/// مدخل واحد في المفتاح: لون + اسم الحكم كما في مفتاح دار المعرفة.
class TajweedGuideEntry {
  const TajweedGuideEntry(this.color, this.name);
  final Color color;
  final String name;
}

/// ثمانية مداخل دار المعرفة. القيم دي **حبر الطبع**، مقيسة من نقاط المفتاح
/// المطبوع تحت صفحة ٣٥٠ من طبعة المجود (كل نقطة ٣٣×٣٣ بكسل)، مش من لوحة
/// الخط الرقمي: الطبع بيرسم قاعدتي المد بماجنتا، والخط بيرسمهم بأحمر.
const List<TajweedGuideEntry> kDarAlMarifaKey = <TajweedGuideEntry>[
  TajweedGuideEntry(Color(0xFFF8BE19), 'مدّ حركتين'),
  TajweedGuideEntry(Color(0xFFEC8618), 'مدّ ٢ أو ٤ أو ٦ جوازًا'),
  TajweedGuideEntry(Color(0xFFE21181), 'مدّ واجب ٤ أو ٥ حركات'),
  TajweedGuideEntry(Color(0xFFB10F67), 'مدّ ٦ حركات لزومًا'),
  TajweedGuideEntry(Color(0xFF0D9747), 'إخفاء ومواقع الغنّة (حركتين)'),
  TajweedGuideEntry(Color(0xFFA8A8A6), 'إدغام، وما لا يُلفظ'),
  TajweedGuideEntry(Color(0xFF0D6D94), 'تفخيم'),
  TajweedGuideEntry(Color(0xFF15A3E0), 'قلقلة'),
];

class TajweedGuideScreen extends StatelessWidget {
  const TajweedGuideScreen({super.key, this.style = MushafStyle.tezhip});

  final MushafStyle style;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF3F6B52),
        appBar: AppBar(
          backgroundColor: const Color(0xFF3F6B52),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          title: const Text(
            'التجويد',
            style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
          ),
        ),
        body: Center(
          child: Container(
            margin: const EdgeInsets.all(14),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF7EFD8),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Text(
                  'دليل وقواعد ألوان التجويد',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E3B2A),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDF8EC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE0D3AE)),
                  ),
                  child: Column(
                    children: <Widget>[
                      for (int i = 0; i < kDarAlMarifaKey.length; i += 2)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: <Widget>[
                              Expanded(child: _entry(kDarAlMarifaKey[i])),
                              const SizedBox(width: 12),
                              Expanded(
                                child: i + 1 < kDarAlMarifaKey.length
                                    ? _entry(kDarAlMarifaKey[i + 1])
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _entry(TajweedGuideEntry e) {
    return Row(
      children: <Widget>[
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(color: e.color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            e.name,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF23301F),
            ),
          ),
        ),
      ],
    );
  }
}
