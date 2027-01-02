import 'adhan_library.dart';

/// أصوات الأذان المتاحة في التطبيق.
///
/// التطبيق ما بيضمّنش أي تسجيل: نغمة الجهاز، وملف من جهاز المستخدم،
/// وتسجيلات بتتنزّل من مكتبة roaa-audio بعد التحقق من الحجم والبصمة.
class AdhanSound {
  const AdhanSound({
    required this.id,
    required this.name,
    required this.asset,
    this.durationSeconds = 0,
    this.muezzin,
    this.shortLine,
    this.country,
    this.credit,
    this.licence,
    this.sourceUrl,
    this.remote = false,
    this.fileName = '',
    this.bytes,
    this.sha256,
  });

  final String id;
  final String name;

  /// مسار الملف جوه assets/ (نص فاضي = نغمة الجهاز أو ملف محلي).
  final String asset;
  final int durationSeconds;

  /// اسم المؤذن صاحب الصوت (مش صاحب الملف).
  final String? muezzin;

  /// السطر القصير اللي بيظهر في القايمة: البلد واسم الشيخ.
  final String? shortLine;

  final String? country;

  /// صاحب التسجيل والمصدر والرخصة، للكريدت.
  final String? credit;
  final String? licence;
  final String? sourceUrl;

  /// إدخال من المكتبة البعيدة: بيتنزّل ويتحقق قبل الاستخدام.
  final bool remote;
  final String fileName;
  final int? bytes;
  final String? sha256;

  bool get isDeviceTone => asset.isEmpty && id == 'device';

  /// ملف اختاره المستخدم من جهازه — مش ملف مضمّن، ومش محتاج رخصة.
  bool get isLocal => id == 'local';

  /// بيقرا إدخال من الفهرس البعيد. أي إدخال ناقص بيرجع null بدل ما يوقع
  /// الشاشة.
  static AdhanSound? fromLibrary(Object? raw) {
    if (raw is! Map) return null;
    final Object? id = raw['id'];
    final Object? name = raw['name'];
    final Object? file = raw['file'];
    if (id is! String || id.isEmpty) return null;
    if (name is! String || name.isEmpty) return null;
    if (file is! String || file.isEmpty) return null;
    final Object? bytes = raw['bytes'];
    final Object? sha = raw['sha256'];
    final Object? duration = raw['durationSeconds'];
    final String? country = raw['country'] is String ? raw['country'] as String : null;
    final String? muezzin = raw['muezzin'] is String ? raw['muezzin'] as String : null;
    return AdhanSound(
      id: 'lib:$id',
      name: name,
      asset: '',
      remote: true,
      fileName: file,
      bytes: bytes is num ? bytes.toInt() : null,
      sha256: sha is String ? sha : null,
      durationSeconds: duration is num ? duration.toInt() : 0,
      muezzin: muezzin,
      country: country,
      shortLine: <String?>[country, muezzin == null ? null : 'الشيخ $muezzin']
          .whereType<String>()
          .join(' · '),
      credit: raw['credit'] is String ? raw['credit'] as String : null,
      licence: raw['licence'] is String ? raw['licence'] as String : null,
      sourceUrl: raw['sourceUrl'] is String ? raw['sourceUrl'] as String : null,
    );
  }

  Map<String, Object?> toLibraryMap() => <String, Object?>{
        'id': id.startsWith('lib:') ? id.substring(4) : id,
        'name': name,
        'muezzin': muezzin,
        'country': country,
        'file': fileName,
        'bytes': bytes,
        'sha256': sha256,
        'durationSeconds': durationSeconds,
        'credit': credit,
        'licence': licence,
        'sourceUrl': sourceUrl,
      };
}

/// التسجيلات اللي بتُشحن جوّه التطبيق (assets/audio)، ومش محتاجة نت ولا
/// تنزيل. الكريدت والرخصة والمصدر مأخوذين من فهرس roaa-audio نفسه، وأي
/// إضافة هنا لازم تكون معاها الأربعة (فيه اختبار بيفشل من غيرهم).
const List<AdhanSound> bundledAdhanSounds = <AdhanSound>[
  AdhanSound(
    id: 'qassas',
    name: 'الشيخ محمد مروان قصاص',
    asset: 'assets/audio/adhan_qassas.m4a',
    durationSeconds: 246,
    muezzin: 'محمد بن مروان قصاص',
    shortLine: 'السعودية · ٤:٠٦',
    country: 'السعودية',
    credit: 'محمد بن مروان قصاص — الملف قدّمه مالك التطبيق',
    licence: 'لا رخصة من الناشر — مضمّن بقرار ومسؤولية مالك التطبيق',
    sourceUrl: 'https://youtu.be/MzkQR4_QiZY',
    fileName: 'adhan_qassas.m4a',
    bytes: 4983716,
    sha256: '06f7ddb79cea03696968bc104c3a390b0589b7495c2aba3077f442373f81542e',
  ),
  AdhanSound(
    id: 'qatami',
    name: 'الشيخ ناصر القطامي',
    asset: 'assets/audio/adhan_qatami.m4a',
    durationSeconds: 135,
    muezzin: 'ناصر القطامي',
    shortLine: 'السعودية · ٢:١٠',
    country: 'السعودية',
    credit: 'ناصر القطامي — Internet Archive',
    licence: 'لا رخصة ممنوحة من المصدر — مضمّن بقرار ومسؤولية مالك التطبيق',
    sourceUrl: 'https://archive.org',
    fileName: 'adhan_qatami.m4a',
    bytes: 2112258,
    sha256: '5e5e6cdec8e41827bc1445d35c7d0001315dcb427550f0a63a2e1a30b1e3d7f5',
  ),
];

/// معرّفات التسجيلات المضمّنة — عشان المكتبة ما تعرضهاش مرتين.
Set<String> get bundledAdhanIds =>
    bundledAdhanSounds.map((AdhanSound s) => s.id).toSet();

/// الاختيار الافتراضي: نغمة المنبه في الجهاز.
const AdhanSound deviceTone = AdhanSound(
  id: 'device',
  name: 'نغمة المنبه في الجهاز',
  asset: '',
);

/// ملف صوت يختاره المستخدم من جهازه.
const AdhanSound localSound = AdhanSound(
  id: 'local',
  name: 'ملف من الجهاز',
  asset: '',
  shortLine: 'من جهازك',
  credit: 'من جهاز المستخدم',
  licence: 'ملف المستخدم نفسه',
  sourceUrl: 'device',
);

/// الأصوات المتاحة: نغمة الجهاز، الملف المحلي، وتسجيلات المكتبة.
List<AdhanSound> get adhanSounds => AdhanLibrary.instance.allSounds;

AdhanSound adhanSoundById(String id) {
  for (final AdhanSound sound in adhanSounds) {
    if (sound.id == id) return sound;
  }
  return deviceTone;
}
