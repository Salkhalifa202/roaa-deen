import 'package:deen/features/quran/quran_audio_player.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';

AudioSource _src(String url) => AudioSource.uri(Uri.parse(url));

void main() {
  test('بدون فاصل: القايمة زي ما هي', () {
    final List<AudioSource> inList = <AudioSource>[
      _src('https://x/1.mp3'),
      _src('https://x/2.mp3'),
      _src('https://x/3.mp3'),
    ];
    expect(withAyahGaps(inList, null).length, 3);
    expect(withAyahGaps(inList, Duration.zero).length, 3);
  });

  test('فاصل ثانيتين: سكوت بين كل آية واللي بعدها، ومفيش سكوت بعد الأخيرة', () {
    final List<AudioSource> inList = <AudioSource>[
      _src('https://x/1.mp3'),
      _src('https://x/2.mp3'),
      _src('https://x/3.mp3'),
    ];
    final List<AudioSource> out = withAyahGaps(inList, const Duration(seconds: 2));
    expect(out.length, 5);
    expect(out[0], same(inList[0]));
    expect(out[1], isA<SilenceAudioSource>());
    expect((out[1] as SilenceAudioSource).duration, const Duration(seconds: 2));
    expect(out[2], same(inList[1]));
    expect(out[3], isA<SilenceAudioSource>());
    expect(out[4], same(inList[2]));
  });

  test('آية واحدة: مفيش سكوت خالص', () {
    final List<AudioSource> one = <AudioSource>[_src('https://x/1.mp3')];
    expect(withAyahGaps(one, const Duration(seconds: 5)).length, 1);
  });

  test('لفة الفاصل: بدون ← ثانيتان ← خمس ← بمقدار الآية ← بدون', () {
    expect(nextAyahGap(AyahGap.none), AyahGap.two);
    expect(nextAyahGap(AyahGap.two), AyahGap.five);
    expect(nextAyahGap(AyahGap.five), AyahGap.ayah);
    expect(nextAyahGap(AyahGap.ayah), AyahGap.none);
  });

  test('«بمقدار الآية» مش فاصل ثابت: بيتشغّل آية-آية، فمفيش سكوت في القايمة', () {
    expect(AyahGap.ayah.duration, isNull);
    final List<AudioSource> inList = <AudioSource>[
      _src('https://x/1.mp3'),
      _src('https://x/2.mp3'),
    ];
    expect(withAyahGaps(inList, AyahGap.ayah.duration).length, 2);
  });
}
