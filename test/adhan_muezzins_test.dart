import 'package:deen/features/prayer/adhan_muezzins.dart';
import 'package:deen/features/prayer/adhan_sounds.dart';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// قايمة المؤذنين: ٢٠ اسم زي ما صاحب التطبيق طلبهم بالحرف، وكل تسجيل
/// مربوط بمعرّف موجود فعلًا في مكتبة الأصوات — مفيش معرّف وهمي.
void main() {
  test('٢٠ مؤذن بترتيب الطلب وأسماء فريدة', () {
    expect(adhanMuezzins.length, 20);
    final Set<String> ids =
        adhanMuezzins.map((AdhanMuezzin m) => m.id).toSet();
    expect(ids.length, 20);
    expect(adhanMuezzins.first.label, 'أذان (المدينة)');
    expect(adhanMuezzins.last.label, 'أذان (صيام المروسي)');
  });

  test('كل تسجيل مربوط بصوت موجود فعلًا', () {
    for (final AdhanMuezzin m in adhanMuezzins) {
      final String? id = m.soundId;
      if (id == null) continue;
      if (id.startsWith('lib:')) {
        // تسجيل من المكتبة البعيدة: بنتأكد إن معرّفه معلن، لأن الفهرس
        // بيتحمّل من الشبكة ومش متاح في الاختبار.
        expect(
          libraryRecordingIds.contains(id.substring(4)),
          isTrue,
          reason: m.label,
        );
        continue;
      }
      final AdhanSound sound = adhanSoundById(id);
      expect(sound.id, id, reason: m.label);
      expect(sound.isDeviceTone, isFalse, reason: m.label);
    }
  });

  test('اللي مالوش تسجيل مش بيتعدّ في المتاح', () {
    expect(
      adhanMuezzinsWithRecording.length,
      adhanMuezzins.where((AdhanMuezzin m) => m.hasRecording).length,
    );
    expect(
      adhanMuezzins.where((AdhanMuezzin m) => !m.hasRecording).length,
      20 - adhanMuezzinsWithRecording.length,
    );
  });

  test('العلم مربوط ببلد، ومفيش علم من غير بلد', () {
    for (final AdhanMuezzin m in adhanMuezzins) {
      if (m.flagCode == null) continue;
      expect(m.country, isNotNull, reason: m.label);
      expect(
        File('assets/flags/${m.flagCode}.png').existsSync(),
        isTrue,
        reason: '${m.label} — ${m.flagCode}.png مش موجود في assets/flags',
      );
    }
  });
}
