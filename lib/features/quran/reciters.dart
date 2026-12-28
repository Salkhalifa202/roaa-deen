/// قرّاء القرآن المتاحين في التطبيق، وتلاوات كل واحد منهم.
///
/// البيانات دي متطابقة مع كتالوج MP3Quran (الإصدار الرابع) اللي اتقرا منه
/// فعلًا وقت الكتابة: الكود، والرواية، ونوع التلاوة، وعدد السور المتاحة.
/// الأكواد هي اللي بتتخزّن، مش الأرقام — الأرقام بتتغيّر عندهم والأكواد ثابتة.
///
/// التطبيق مش بيضمّن أي صوت: البثّ والتنزيل من سيرفراتهم، والكريدت في NOTICE
/// وفي شاشة الكريدت.
library;

class QuranRecitation {
  const QuranRecitation({
    required this.code,
    required this.riwayah,
    required this.style,
    required this.surahCount,
  });

  /// كود التلاوة زي `mahmoud-husary/r1`.
  final String code;
  final String riwayah;
  final String style;

  /// عدد السور اللي ليها ملف صوت في التلاوة دي.
  final int surahCount;

  String get label => '$riwayah — $style';
}

class QuranReciter {
  const QuranReciter({
    required this.code,
    required this.name,
    required this.recitations,
  });

  final String code;
  final String name;
  final List<QuranRecitation> recitations;
}

/// القرّاء السبعة اللي المستخدم طلبهم بالاسم.
const List<QuranReciter> quranReciters = <QuranReciter>[
  QuranReciter(
    code: 'muhammad-minshawi',
    name: 'محمد صديق المنشاوي',
    recitations: <QuranRecitation>[
      QuranRecitation(
        code: 'muhammad-minshawi/r1',
        riwayah: 'حَفْص عَن عَاصِم',
        style: 'مرتل',
        surahCount: 114,
      ),
      QuranRecitation(
        code: 'muhammad-minshawi/r2',
        riwayah: 'حَفْص عَن عَاصِم',
        style: 'مجوّد',
        surahCount: 114,
      ),
      QuranRecitation(
        code: 'muhammad-minshawi/r3',
        riwayah: 'حَفْص عَن عَاصِم',
        style: 'معلّم',
        surahCount: 114,
      ),
      QuranRecitation(
        code: 'muhammad-minshawi/r4',
        riwayah: 'حَفْص عَن عَاصِم',
        style: 'تسجيل أرشيفي',
        surahCount: 109,
      ),
    ],
  ),
  QuranReciter(
    code: 'mahmoud-husary',
    name: 'محمود خليل الحصري',
    recitations: <QuranRecitation>[
      QuranRecitation(
        code: 'mahmoud-husary/r1',
        riwayah: 'حَفْص عَن عَاصِم',
        style: 'مرتل',
        surahCount: 114,
      ),
      QuranRecitation(
        code: 'mahmoud-husary/r2',
        riwayah: 'حَفْص عَن عَاصِم',
        style: 'مجوّد',
        surahCount: 114,
      ),
      QuranRecitation(
        code: 'mahmoud-husary/r3',
        riwayah: 'وَرْش عَن نَافِع',
        style: 'مرتل',
        surahCount: 114,
      ),
      QuranRecitation(
        code: 'mahmoud-husary/r4',
        riwayah: 'الدُّورِي عَن أَبِي عَمْرو',
        style: 'مرتل',
        surahCount: 114,
      ),
      QuranRecitation(
        code: 'mahmoud-husary/r5',
        riwayah: 'قَالُون عَن نَافِع',
        style: 'مرتل',
        surahCount: 114,
      ),
      QuranRecitation(
        code: 'mahmoud-husary/r6',
        riwayah: 'حَفْص عَن عَاصِم',
        style: 'معلّم',
        surahCount: 114,
      ),
    ],
  ),
  QuranReciter(
    code: 'abdulbasit-abdulsamad',
    name: 'عبدالباسط عبدالصمد',
    recitations: <QuranRecitation>[
      QuranRecitation(
        code: 'abdulbasit-abdulsamad/r1',
        riwayah: 'حَفْص عَن عَاصِم',
        style: 'مجوّد',
        surahCount: 114,
      ),
      QuranRecitation(
        code: 'abdulbasit-abdulsamad/r2',
        riwayah: 'وَرْش عَن نَافِع',
        style: 'مرتل',
        surahCount: 114,
      ),
      QuranRecitation(
        code: 'abdulbasit-abdulsamad/r3',
        riwayah: 'حَفْص عَن عَاصِم',
        style: 'مرتل',
        surahCount: 114,
      ),
    ],
  ),
  QuranReciter(
    code: 'mishary-alafasy',
    name: 'مشاري العفاسي',
    recitations: <QuranRecitation>[
      QuranRecitation(
        code: 'mishary-alafasy/r1',
        riwayah: 'حَفْص عَن عَاصِم',
        style: 'مرتل',
        surahCount: 114,
      ),
      QuranRecitation(
        code: 'mishary-alafasy/r2',
        riwayah: 'الدُّورِي عَن الكِسَائِي',
        style: 'مرتل',
        surahCount: 6,
      ),
    ],
  ),
  QuranReciter(
    code: 'maher-muaiqly',
    name: 'ماهر المعيقلي',
    recitations: <QuranRecitation>[
      QuranRecitation(
        code: 'maher-muaiqly/r1',
        riwayah: 'حَفْص عَن عَاصِم',
        style: 'مرتل',
        surahCount: 114,
      ),
      QuranRecitation(
        code: 'maher-muaiqly/r2',
        riwayah: 'حَفْص عَن عَاصِم',
        style: 'معلّم',
        surahCount: 38,
      ),
      QuranRecitation(
        code: 'maher-muaiqly/r3',
        riwayah: 'حَفْص عَن عَاصِم',
        style: 'مجوّد',
        surahCount: 114,
      ),
    ],
  ),
  QuranReciter(
    code: 'abdulrahman-sudais',
    name: 'عبدالرحمن السديس',
    recitations: <QuranRecitation>[
      QuranRecitation(
        code: 'abdulrahman-sudais/r1',
        riwayah: 'حَفْص عَن عَاصِم',
        style: 'مرتل',
        surahCount: 114,
      ),
    ],
  ),
  QuranReciter(
    code: 'yasser-dosari',
    name: 'ياسر الدوسري',
    recitations: <QuranRecitation>[
      QuranRecitation(
        code: 'yasser-dosari/r1',
        riwayah: 'حَفْص عَن عَاصِم',
        style: 'مرتل',
        surahCount: 114,
      ),
    ],
  ),
];

/// القارئ بالكود، أو أول قارئ لو الكود مش معروف.
QuranReciter reciterByCode(String code) {
  for (final QuranReciter reciter in quranReciters) {
    if (reciter.code == code) return reciter;
  }
  return quranReciters.first;
}

/// التلاوة المختارة: الكود لو موجود، وإلا أول تلاوة للقارئ.
QuranRecitation recitationByCode(String code) {
  for (final QuranReciter reciter in quranReciters) {
    for (final QuranRecitation recitation in reciter.recitations) {
      if (recitation.code == code) return recitation;
    }
  }
  return quranReciters.first.recitations.first;
}

// ---------------------------------------------------------------------------
// الكريدت والحقوق — منقولة حرفيًا من موقع المصدر.
// ---------------------------------------------------------------------------

const String mp3quranSourceUrl = 'https://www.mp3quran.net';
const String mp3quranApiUrl = 'https://api.mp3quran.net/v4';
const String mp3quranRightsUrl = 'https://www.mp3quran.net/ar/privacy';

/// النص العربي كما هو في صفحة الخصوصية، قسم «الحقوق».
const String mp3quranRightsAr =
    'الحقوق: جميع الحقوق متاحة للجميع و يحق لأي زائر أو مطور استخدام اي مادة '
    'أو رابط من الموقع';

/// نفس النص في النصف الإنجليزي من الصفحة، قسم «Copyrights».
const String mp3quranRightsEn =
    'Copyrights: All rights are available to everyone, and we allow any visitor '
    'or developer to copy any material or use any link on the websites';

/// تاريخ قراءة النص من الموقع.
const String mp3quranRightsReadOn = '28 ديسمبر 2026';

/// التطبيق مش بيضمّن أي تلاوة: البثّ والتنزيل من سيرفراتهم مباشرة.
const String mp3quranUsageNote =
    'تُبثّ التلاوات وتُحمَّل من سيرفرات MP3Quran مباشرة، ولا يضمّن التطبيق أي '
    'ملف صوت ولا يعيد استضافته.';

/// تنبيه لازم يظهر مع الكريدت: الموقع موزّع مش مالك الأداء.
const String mp3quranDistributorNote =
    'MP3Quran موزّع للتلاوات وليس مالكها: الأداء نفسه ملك القرّاء. الحقوق '
    'المذكورة أعلاه للموقع على مواده وروابطه، ولا يوجد في التطبيق أي ادعاء بملكية '
    'التلاوات.';
