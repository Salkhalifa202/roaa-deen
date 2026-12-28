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
    this.credit,
    this.licence,
    this.sourceUrl,
  });

  final String id;
  final String name;

  /// مسار الملف جوه assets/ (نص فاضي = نغمة المنبه في الجهاز).
  final String asset;
  final int durationSeconds;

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

/// التسجيلات المضمّنة. بتتضاف هنا بعد ما الرخصة تتحقق وتتكتب في NOTICE.
const List<AdhanSound> adhanSounds = <AdhanSound>[deviceTone];

AdhanSound adhanSoundById(String id) {
  for (final AdhanSound sound in adhanSounds) {
    if (sound.id == id) return sound;
  }
  return deviceTone;
}
