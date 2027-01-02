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
    this.flag,
    this.soundId,
  });

  final String id;

  /// الاسم زي ما صاحب التطبيق كتبه بالحرف.
  final String label;

  final String? country;
  final String? flag;

  /// معرّف التسجيل في مكتبة الأصوات، أو null لو مفيش تسجيل متاح.
  final String? soundId;

  bool get hasRecording => soundId != null;
}

const List<AdhanMuezzin> adhanMuezzins = <AdhanMuezzin>[
  AdhanMuezzin(
    id: 'madinah',
    label: 'أذان (المدينة)',
    country: 'السعودية',
    flag: '🇸🇦',
  ),
  AdhanMuezzin(
    id: 'madinah_1952',
    label: 'أذان (المدينة - ١٩٥٢)',
    country: 'السعودية',
    flag: '🇸🇦',
  ),
  AdhanMuezzin(
    id: 'qatami',
    label: 'أذان (ناصر القطامي)',
    country: 'السعودية',
    flag: '🇸🇦',
    soundId: 'qatami',
  ),
  AdhanMuezzin(
    id: 'abdulbasit',
    label: 'أذان (عبد الباسط عبد الصمد)',
    country: 'مصر',
    flag: '🇪🇬',
  ),
  AdhanMuezzin(
    id: 'makkah',
    label: 'أذان (مكة)',
    country: 'السعودية',
    flag: '🇸🇦',
    soundId: 'lib:makkah',
  ),
  AdhanMuezzin(
    id: 'egypt',
    label: 'أذان (مصر)',
    country: 'مصر',
    flag: '🇪🇬',
  ),
  AdhanMuezzin(
    id: 'aleppo',
    label: 'أذان (حلب)',
    country: 'سوريا',
    flag: '🇸🇾',
  ),
  AdhanMuezzin(
    id: 'suraihi',
    label: 'أذان (عبد المجيد سلامة السريحي)',
    soundId: 'lib:suraihi',
  ),
  AdhanMuezzin(
    id: 'nafis',
    label: 'أذان (أحمد النفيس)',
  ),
  AdhanMuezzin(
    id: 'bosnia',
    label: 'أذان (البوسنة)',
    country: 'البوسنة',
    flag: '🇧🇦',
  ),
  AdhanMuezzin(
    id: 'afasy',
    label: 'أذان (العفاسي)',
    country: 'الكويت',
    flag: '🇰🇼',
  ),
  AdhanMuezzin(
    id: 'dughairi',
    label: 'حمد الدغيري',
  ),
  AdhanMuezzin(
    id: 'morocco',
    label: 'أذان (المغرب)',
    country: 'المغرب',
    flag: '🇲🇦',
  ),
  AdhanMuezzin(
    id: 'yamani',
    label: 'أذان (وديع حمادي اليماني)',
    country: 'اليمن',
    flag: '🇾🇪',
  ),
  AdhanMuezzin(
    id: 'maati',
    label: 'أذان (يوسف المعاطي)',
  ),
  AdhanMuezzin(
    id: 'aqsa',
    label: 'أذان (الأقصى)',
    country: 'فلسطين',
    flag: '🇵🇸',
  ),
  AdhanMuezzin(
    id: 'fakhri',
    label: 'أذان (فخري يونيك)',
  ),
  AdhanMuezzin(
    id: 'muzammil',
    label: 'أذان (مزمل)',
  ),
  AdhanMuezzin(
    id: 'bihnan',
    label: 'أذان (سليم بهنان)',
  ),
  AdhanMuezzin(
    id: 'marousi',
    label: 'أذان (صيام المروسي)',
  ),
];

/// معرّفات التسجيلات اللي في مكتبة roaa-audio البعيدة (بتتنزّل عند الطلب).
/// أي معرّف هنا لازم يكون موجود في `index.json` في مستودع roaa-audio،
/// والاختبار بيتأكد من الصيغة.
const Set<String> libraryRecordingIds = <String>{'suraihi', 'makkah'};

/// المؤذنين اللي عندهم تسجيل فعلي في التطبيق دلوقتي.
List<AdhanMuezzin> get adhanMuezzinsWithRecording =>
    adhanMuezzins.where((AdhanMuezzin m) => m.hasRecording).toList();
