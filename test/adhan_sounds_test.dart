import 'package:deen/features/prayer/adhan_sounds.dart';
import 'package:flutter_test/flutter_test.dart';

/// انضباط الترخيص مكتوب في الكود نفسه: أي تسجيل بيتضاف لازم يكون معاه
/// رخصته ومصدره وكريدت صاحبه، وإلا الاختبار بيفشل قبل ما الملف يدخل التطبيق.
void main() {
  test('أي تسجيل مضمّن لازم يحمل رخصة ومصدر وكريدت', () {
    for (final AdhanSound sound in adhanSounds) {
      if (sound.isDeviceTone || sound.isLocal) continue;
      if (sound.remote) {
        // تسجيل المكتبة: بيتطلب كريدت ورخصة ومصدر وبصمة وحجم.
        expect(sound.credit, isNotEmpty, reason: '${sound.id}: كريدت ناقص');
        expect(sound.licence, isNotEmpty, reason: '${sound.id}: رخصة ناقصة');
        expect(sound.sourceUrl, isNotNull, reason: '${sound.id}: مصدر ناقص');
        expect(sound.sha256, isNotNull, reason: '${sound.id}: بصمة ناقصة');
        expect(sound.bytes, isNotNull, reason: '${sound.id}: حجم ناقص');
        continue;
      }
      expect(sound.licence, isNotNull, reason: '${sound.id}: رخصة ناقصة');
      expect(sound.licence, isNotEmpty, reason: '${sound.id}: رخصة فاضية');
      expect(sound.credit, isNotNull, reason: '${sound.id}: كريدت ناقص');
      expect(sound.sourceUrl, isNotNull, reason: '${sound.id}: مصدر ناقص');
      expect(sound.asset, startsWith('assets/audio/'),
          reason: '${sound.id}: المسار لازم يكون جوه assets/audio/');
    }
  });

  test('نغمة الجهاز أول القايمة ومالهاش ملف', () {
    expect(adhanSounds.first.id, 'device');
    expect(deviceTone.isDeviceTone, isTrue);
    expect(deviceTone.asset, isEmpty);
  });

  test('التسجيلات المضمّنة جوّه التطبيق وليها مسار ورخصة وكريدت', () {
    expect(bundledAdhanSounds, isNotEmpty);
    for (final AdhanSound sound in bundledAdhanSounds) {
      expect(sound.asset, startsWith('assets/audio/'));
      expect(sound.remote, isFalse);
      expect(sound.licence, isNotEmpty);
      expect(sound.credit, isNotEmpty);
      expect(sound.sourceUrl, isNotNull);
    }
  });

  test('المضمّن بيظهر في قايمة الأصوات من غير نت', () {
    for (final AdhanSound sound in bundledAdhanSounds) {
      expect(
        adhanSounds.any((AdhanSound s) => s.id == sound.id && s.asset == sound.asset),
        isTrue,
        reason: '${sound.id} مش ظاهر في القايمة',
      );
    }
  });

  test('معرّف مش معروف بيرجع لنغمة المنبه بدل ما يفشل', () {
    expect(adhanSoundById('unknown-id').id, 'device');
    expect(adhanSoundById('device').id, 'device');
  });
}
