/// قايمة المؤذنين اللي طلبها صاحب التطبيق، بنفس ترتيب طلبه.
///
/// [flag] علم البلد اللي بيتعرض جنب الاسم. اللي مش متأكد منه سايبه فاضي
/// عشان الشاشة تعرض أيقونة محايدة بدل علم غلط — العلم الغلط أسوأ من مفيش
/// علم. [soundId] هو معرّف التسجيل في [AdhanSound] لو التسجيل متاح.
library;

class AdhanMuezzin {
  const AdhanMuezzin({
    required this.id,
    required this.label,
    this.country,
    this.flagCode,
    this.soundId,
  });

  final String id;

  /// الاسم زي ما صاحب التطبيق كتبه بالحرف.
  final String label;

  final String? country;

  /// كود العلم (ISO 3166-1 alpha-2) لصورة العلم في assets/flags.
  /// فاضي = البلد مش متأكد منه، والشاشة بتعرض أيقونة محايدة.
  final String? flagCode;

  /// معرّف التسجيل في مكتبة الأصوات، أو null لو مفيش تسجيل متاح.
  final String? soundId;

  bool get hasRecording => soundId != null;
}

const List<AdhanMuezzin> adhanMuezzins = <AdhanMuezzin>[
  AdhanMuezzin(
    id: 'madinah',
    label: 'أذان (المدينة)',
    country: 'السعودية',
    flagCode: 'sa',
    soundId: 'lib:madani',
  ),
  AdhanMuezzin(
    id: 'madinah_1952',
    label: 'أذان (المدينة - ١٩٥٢)',
    country: 'السعودية',
    flagCode: 'sa',
  ),
  AdhanMuezzin(
    id: 'qatami',
    label: 'أذان (ناصر القطامي)',
    country: 'السعودية',
    flagCode: 'sa',
    soundId: 'qatami',
  ),
  AdhanMuezzin(
    id: 'abdulbasit',
    label: 'أذان (عبد الباسط عبد الصمد)',
    country: 'مصر',
    flagCode: 'eg',
    soundId: 'lib:abdulbasit',
  ),
  AdhanMuezzin(
    id: 'makkah',
    label: 'أذان (مكة)',
    country: 'السعودية',
    flagCode: 'sa',
    soundId: 'lib:makkah',
  ),
  AdhanMuezzin(
    id: 'egypt',
    label: 'أذان (مصر)',
    country: 'مصر',
    flagCode: 'eg',
    soundId: 'lib:egypt',
  ),
  AdhanMuezzin(
    id: 'aleppo',
    label: 'أذان (حلب)',
    country: 'سوريا',
    flagCode: 'sy',
  ),
  AdhanMuezzin(
    id: 'suraihi',
    label: 'أذان (عبد المجيد سلامة السريحي)',
    soundId: 'lib:suraihi',
  ),
  AdhanMuezzin(
    id: 'nafis',
    label: 'أذان (أحمد النفيس)',
    country: 'الكويت',
    flagCode: 'kw',
    soundId: 'lib:nafees',
  ),
  AdhanMuezzin(
    id: 'bosnia',
    label: 'أذان (البوسنة)',
    country: 'البوسنة',
    flagCode: 'ba',
  ),
  AdhanMuezzin(
    id: 'afasy',
    label: 'أذان (العفاسي)',
    country: 'الكويت',
    flagCode: 'kw',
    soundId: 'lib:afasy',
  ),
  AdhanMuezzin(
    id: 'dughairi',
    label: 'حمد الدغيري',
    country: 'السعودية',
    flagCode: 'sa',
    soundId: 'lib:dughairi',
  ),
  AdhanMuezzin(
    id: 'morocco',
    label: 'أذان (المغرب)',
    country: 'المغرب',
    flagCode: 'ma',
  ),
  AdhanMuezzin(
    id: 'yamani',
    label: 'أذان (وديع حمادي اليماني)',
    country: 'اليمن',
    flagCode: 'ye',
    soundId: 'lib:yamani',
  ),
  AdhanMuezzin(
    id: 'maati',
    label: 'أذان (يوسف المعاطي)',
    country: 'مصر',
    flagCode: 'eg',
  ),
  AdhanMuezzin(
    id: 'aqsa',
    label: 'أذان (الأقصى)',
    country: 'فلسطين',
    flagCode: 'ps',
    soundId: 'lib:aqsa',
  ),
  AdhanMuezzin(
    id: 'fakhri',
    label: 'أذان (فخري يونيك)',
  ),
  AdhanMuezzin(
    id: 'muzammil',
    label: 'أذان (مزمل)',
    country: 'إندونيسيا',
    flagCode: 'id',
  ),
  AdhanMuezzin(
    id: 'bihnan',
    label: 'أذان (سليم بهنان)',
    country: 'إندونيسيا',
    flagCode: 'id',
  ),
  AdhanMuezzin(
    id: 'marousi',
    label: 'أذان (صيام المروسي)',
  ),
];

/// معرّفات التسجيلات اللي في مكتبة roaa-audio البعيدة (بتتنزّل عند الطلب).
/// أي معرّف هنا لازم يكون موجود في `index.json` في مستودع roaa-audio،
/// والاختبار بيتأكد من الصيغة.
const Set<String> libraryRecordingIds = <String>{
  'suraihi',
  'makkah',
  'madani',
  'abdulbasit',
  'aqsa',
  'nafees',
  'haramfajr',
  'egypt',
  'afasy',
  'dughairi',
  'yamani',
};

/// المؤذنين اللي عندهم تسجيل فعلي في التطبيق دلوقتي.
List<AdhanMuezzin> get adhanMuezzinsWithRecording =>
    adhanMuezzins.where((AdhanMuezzin m) => m.hasRecording).toList();
