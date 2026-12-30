import 'package:deen/features/quran/ayah_audio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('resolveUrl', () {
    test('المسار النسبي بيتحول على verses.quran.com', () {
      expect(
        AyahAudio.resolveUrl('Alafasy/mp3/002001.mp3'),
        'https://verses.quran.com/Alafasy/mp3/002001.mp3',
      );
    });

    test('المسار البروتوكول-نسبي بيتحول لـhttps على نفس الهوست', () {
      expect(
        AyahAudio.resolveUrl('//mirrors.quranicaudio.com/everyayah/Husary_64kbps/001001.mp3'),
        'https://mirrors.quranicaudio.com/everyayah/Husary_64kbps/001001.mp3',
      );
    });

    test('الرابط الكامل بيفضل زي ما هو', () {
      const String url = 'https://example.test/a.mp3';
      expect(AyahAudio.resolveUrl(url), url);
    });
  });

  group('supports', () {
    test('التلاوات المربوطة بس هي اللي ليها صوت آية-آية', () {
      expect(AyahAudio.supports('mishary-alafasy/r1'), isTrue);
      expect(AyahAudio.supports('maher-muaiqly/r1'), isFalse);
      expect(AyahAudio.supports('yasser-dosari/r1'), isFalse);
      expect(AyahAudio.idFor('abdulrahman-sudais/r1'), 3);
      expect(AyahAudio.idFor('maher-muaiqly/r1'), isNull);
    });
  });

  group('buildAyahQueue', () {
    test('بياخد روابط الآيات الصح بالترتيب', () {
      final AyahQueue q = buildAyahQueue(
        range: const AyahRange(surah: 2, from: 2, to: 3),
        urls: <String>['a1', 'a2', 'a3', 'a4'],
      );
      expect(q.urls, <String>['a2', 'a3']);
      expect(q.ayahs, <int>[2, 3]);
    });

    test('التكرار بيكرر الآية بالترتيب', () {
      final AyahQueue q = buildAyahQueue(
        range: const AyahRange(surah: 2, from: 2, to: 2),
        urls: <String>['a1', 'a2'],
        repeat: 3,
      );
      expect(q.ayahs, <int>[2, 2, 2]);
      expect(q.urls.length, 3);
    });

    test('آية بره قائمة الروابط بتتخطى بدل ما تتحسب غلط', () {
      final AyahQueue q = buildAyahQueue(
        range: const AyahRange(surah: 2, from: 1, to: 3),
        urls: <String>['a1'],
      );
      expect(q.ayahs, <int>[1]);
      expect(q.urls.length, 1);
    });
  });

  group('AyahRange', () {
    test('العدد والآيات بالترتيب', () {
      const AyahRange r = AyahRange(surah: 2, from: 255, to: 257);
      expect(r.count, 3);
      expect(r.ayahs, <int>[255, 256, 257]);
      expect(r.isValid, isTrue);
    });

    test('نطاق مقلوب مش صالح', () {
      const AyahRange r = AyahRange(surah: 2, from: 10, to: 9);
      expect(r.isValid, isFalse);
    });

    test('slice بياخد جزء من النطاق وبيقف عند الآخر', () {
      const AyahRange r = AyahRange(surah: 2, from: 5, to: 10);
      expect(r.slice(0, 3).ayahs, <int>[5, 6, 7]);
      expect(r.slice(3, 3).ayahs, <int>[8, 9, 10]);
      expect(r.slice(4, 10).ayahs, <int>[9, 10]);
    });

    test('من آية لآخر السورة والسورة كاملة', () {
      expect(rangeToEnd(36, 10, 83).ayahs.last, 83);
      expect(fullSurah(36, 83).count, 83);
    });
  });
}
