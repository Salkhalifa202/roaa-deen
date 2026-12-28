/// أصوات الأذان المتاحة في التطبيق.
///
/// كل تسجيل مضبوط هنا باسمه وملفه ورخصته، والملف نفسه في assets/audio/.
/// الأصل بيتحفظ زي ما اتنزّل بالظبط، والنسخة المطبَّعة (لو موجودة) ملف تاني
/// منفصل — عشان رخصة الأصل تفضل مربوطة بالأصل بس.
class AdhanSound {
  const AdhanSound({
    required this.id,
    required this.name,
    required this.asset,
    this.durationSeconds = 0,
    this.muezzin,
    this.shortLine,
    this.credit,
    this.licence,
    this.sourceUrl,
  });

  final String id;
  final String name;

  /// مسار الملف جوه assets/ (نص فاضي = نغمة المنبه في الجهاز).
  final String asset;
  final int durationSeconds;

  /// اسم المؤذن صاحب الصوت (مش صاحب الملف).
  final String? muezzin;

  /// السطر القصير اللي بيظهر في القايمة: البلد واسم الشيخ. التفاصيل
  /// الكاملة (المصدر والرخصة والكريدت) في صفحة الحقوق.
  final String? shortLine;

  /// صاحب التسجيل والمصدر والرخصة، للكريدت.
  final String? credit;
  final String? licence;
  final String? sourceUrl;

  bool get isDeviceTone => asset.isEmpty && id == 'device';

  /// ملف اختاره المستخدم من جهازه — مش ملف مضمّن، ومش محتاج رخصة.
  bool get isLocal => id == 'local';
}

/// الاختيار الافتراضي: نغمة المنبه في الجهاز.
const AdhanSound deviceTone = AdhanSound(
  id: 'device',
  name: 'نغمة المنبه في الجهاز',
  asset: '',
);

/// تسجيل محمد مروان قصاص (المسجد النبوي) اترجع مؤقتًا لحد ما مالك التطبيق
/// يعتمد النسخة المعدّلة اللي فيها التكبيرات الأربعة. لما يوصل الملف
/// المعتمد بيرجع هنا بنفس سطر الحقوق اللي كان.
///
/// التسجيلات المضمّنة. كل واحد بيحمل مؤذّنه ومصدره وسطر الحقوق بتاعه،
/// والملف نفسه في assets/audio/. الاختبار بيمنع أي إضافة من غيرها.
///
/// نغمة الجهاز هي الافتراضي، والتسجيلات دي اختيار المستخدم مش افتراض.
const AdhanSound localSound = AdhanSound(
  id: 'local',
  name: 'ملف من الجهاز',
  shortLine: 'من جهازك',
  asset: '',
  credit: 'من جهاز المستخدم',
  licence: 'ملف المستخدم نفسه',
  sourceUrl: 'device',
);

const List<AdhanSound> adhanSounds = <AdhanSound>[
  deviceTone,
  localSound,
  AdhanSound(
    id: 'qatami',
    name: 'أذان ناصر القطامي',
    muezzin: 'ناصر القطامي',
    shortLine: 'السعودية · الشيخ ناصر القطامي',
    asset: 'assets/audio/adhan_qatami.m4a',
    durationSeconds: 135,
    credit: 'ناصر القطامي — Internet Archive',
    licence: 'لا رخصة ممنوحة من المصدر — مضمّن بقرار ومسؤولية مالك التطبيق',
    sourceUrl: 'https://archive.org',
  ),
];

AdhanSound adhanSoundById(String id) {
  for (final AdhanSound sound in adhanSounds) {
    if (sound.id == id) return sound;
  }
  return deviceTone;
}
