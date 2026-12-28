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

  /// صاحب التسجيل والمصدر والرخصة، للكريدت.
  final String? credit;
  final String? licence;
  final String? sourceUrl;

  bool get isDeviceTone => asset.isEmpty;
}

/// الاختيار الافتراضي: نغمة المنبه في الجهاز.
const AdhanSound deviceTone = AdhanSound(
  id: 'device',
  name: 'نغمة المنبه في الجهاز',
  asset: '',
);

/// التسجيلات المضمّنة. كل واحد بيحمل مؤذّنه ومصدره وسطر الحقوق بتاعه،
/// والملف نفسه في assets/audio/. الاختبار بيمنع أي إضافة من غيرها.
///
/// نغمة الجهاز هي الافتراضي، والتسجيلات دي اختيار المستخدم مش افتراض.
const List<AdhanSound> adhanSounds = <AdhanSound>[
  deviceTone,
  AdhanSound(
    id: 'qassas',
    name: 'أذان المغرب — المسجد النبوي',
    muezzin: 'محمد بن مروان قصاص',
    asset: 'assets/audio/adhan_qassas.m4a',
    durationSeconds: 227,
    credit: 'محمد بن مروان قصاص — أذان المغرب من رحاب المسجد النبوي، '
        'الملف قدّمه مالك التطبيق',
    licence: 'لا رخصة من الناشر — مضمّن بقرار ومسؤولية مالك التطبيق',
    sourceUrl: 'https://youtu.be/MzkQR4_QiZY',
  ),
  AdhanSound(
    id: 'makkah',
    name: 'أذان الحرم المكي',
    muezzin: 'تسجيل ميداني للحرم المكي',
    asset: 'assets/audio/adhan_makkah.m4a',
    durationSeconds: 197,
    credit: 'Seyfula Islam — Wikimedia Commons',
    licence: 'CC BY 3.0',
    sourceUrl: 'https://commons.wikimedia.org/wiki/'
        'File:Adhan,_Great_Mosque_of_Mecca_-_Jan_21,_2013.webm',
  ),
  AdhanSound(
    id: 'madinah',
    name: 'أذان المسجد النبوي',
    muezzin: 'تسجيل ميداني للمسجد النبوي',
    asset: 'assets/audio/adhan_madinah.m4a',
    durationSeconds: 187,
    credit: 'ejaz215 — Wikimedia Commons',
    licence: 'CC BY 3.0',
    sourceUrl: 'https://commons.wikimedia.org/wiki/'
        'File:33937_ejaz215_call-to-prayer-from-the-prophet-s-mo.ogg',
  ),
  AdhanSound(
    id: 'afasy',
    name: 'أذان مشاري العفاسي',
    muezzin: 'مشاري العفاسي',
    asset: 'assets/audio/adhan_afasy.m4a',
    durationSeconds: 214,
    credit: 'مشاري العفاسي — AlAdhan CDN',
    licence: 'لا رخصة ممنوحة من المصدر — مضمّن بقرار ومسؤولية مالك التطبيق',
    sourceUrl: 'https://www.aladhan.com',
  ),
  AdhanSound(
    id: 'abdulbasit',
    name: 'أذان عبد الباسط عبد الصمد',
    muezzin: 'عبد الباسط عبد الصمد',
    asset: 'assets/audio/adhan_abdulbasit.m4a',
    durationSeconds: 176,
    credit: 'عبد الباسط عبد الصمد — Internet Archive',
    licence: 'لا رخصة ممنوحة من المصدر — مضمّن بقرار ومسؤولية مالك التطبيق',
    sourceUrl: 'https://archive.org',
  ),
  AdhanSound(
    id: 'qatami',
    name: 'أذان ناصر القطامي',
    muezzin: 'ناصر القطامي',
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
