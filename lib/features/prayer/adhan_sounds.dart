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
