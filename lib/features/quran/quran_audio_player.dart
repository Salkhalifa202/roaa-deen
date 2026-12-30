import 'dart:io';

import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import '../../core/strings.dart';
import 'quran_audio_source.dart';
import 'quran_downloads.dart';

/// تشغيل التلاوات: من الملف المتنزّل لو موجود، وإلا بثّ من السيرفر.
///
/// التشغيل في الخلفية بيتم عن طريق just_audio_background، فالإشعار فيه
/// اسم السورة والقارئ وأزرار التشغيل، والتلاوة بتكمّل والشاشة مقفولة.
/// الواجهة اللي شاشة القرآن بتكلّمها — الاختبارات بتحقن نسخة مزيّفة منها
/// عشان الصور (goldens) تبقى من غير مشغّل صوت حقيقي.
abstract class QuranPlayer extends ChangeNotifier {
  bool get playing;
  bool get hasTrack;
  Duration get position;
  Duration? get duration;
  String get surahName;
  String get reciterName;
  String? get error;

  bool isCurrent(String recitationCode, int surah);

  /// هل التشغيل الحالي نطاق آيات (مش سورة كاملة)؟
  bool get isRange;

  /// رقم الآية اللي بتتقرأ دلوقتي لو التشغيل نطاق، وإلا null.
  int? get currentAyah;

  /// يشغّل نطاق آيات: ملف لكل آية، بالترتيب اللي في [urls].
  ///
  /// [ayahs] أرقام الآيات المقابلة لنفس الترتيب — والتكرار بيتبني هنا
  /// بتكرار نفس الآية في القائمة، فمفيش منطق خاص للتكرار في المشغّل.
  Future<void> playRange(
    String recitationCode, {
    required int surah,
    required String surahName,
    required String reciterName,
    required List<String> urls,
    required List<int> ayahs,
  });

  Future<void> play(
    String recitationCode,
    int surah, {
    required String surahName,
    required String reciterName,
  });

  Future<void> toggle();

  Future<void> seek(Duration position);

  Future<void> stop();
}

class QuranAudioPlayer extends QuranPlayer {
  QuranAudioPlayer({
    required this.source,
    required this.downloads,
    AudioPlayer? player,
  }) : _player = player ?? AudioPlayer() {
    _player.playerStateStream.listen((PlayerState state) {
      _playing = state.playing;
      if (state.processingState == ProcessingState.completed) {
        _playing = false;
        _position = Duration.zero;
      }
      notifyListeners();
    });
    _player.positionStream.listen((Duration position) {
      _position = position;
      notifyListeners();
    });
    _player.currentIndexStream.listen((int? index) {
      if (index == null || index == _queueIndex) return;
      _queueIndex = index;
      notifyListeners();
    });
    _player.durationStream.listen((Duration? duration) {
      _duration = duration;
      notifyListeners();
    });
  }

  final QuranAudioSource source;
  final QuranDownloads downloads;
  final AudioPlayer _player;

  bool _playing = false;
  bool _loading = false;
  Duration _position = Duration.zero;
  Duration? _duration;
  String? _recitationCode;
  int? _surah;
  String _surahName = '';
  String _reciterName = '';
  String? _error;
  List<int> _queueAyahs = const <int>[];
  int _queueIndex = 0;

@override
  bool get playing => _playing;
  bool get loading => _loading;
@override
  Duration get position => _position;
@override
  Duration? get duration => _duration;
  String? get recitationCode => _recitationCode;
  int? get surah => _surah;
@override
  String get surahName => _surahName;
@override
  String get reciterName => _reciterName;
@override
  String? get error => _error;
@override
  bool get hasTrack => _surah != null;

  @override
  bool get isRange => _queueAyahs.isNotEmpty;

  @override
  int? get currentAyah =>
      _queueAyahs.isEmpty || _queueIndex >= _queueAyahs.length
          ? null
          : _queueAyahs[_queueIndex];

@override
  bool isCurrent(String recitationCode, int surah) =>
      _recitationCode == recitationCode && _surah == surah;

  /// يشغّل سورة، أو يوقف/يكمّل لو هي نفس السورة الشغالة.
  @override
  Future<void> play(
    String recitationCode,
    int surah, {
    required String surahName,
    required String reciterName,
  }) async {
    if (isCurrent(recitationCode, surah)) {
      if (_playing) {
        await _player.pause();
      } else {
        await _player.play();
      }
      return;
    }

    _loading = true;
    _error = null;
    _recitationCode = recitationCode;
    _surah = surah;
    _surahName = surahName;
    _reciterName = reciterName;
    _position = Duration.zero;
    _duration = null;
    _queueAyahs = const <int>[];
    _queueIndex = 0;
    notifyListeners();

    try {
      final File local = downloads.storage.fileFor(recitationCode, surah);
      final String url = await local.exists()
          ? local.uri.toString()
          : (await source.surahFile(recitationCode, surah)).url;
      await _player.setAudioSource(
        AudioSource.uri(
          Uri.parse(url),
          tag: MediaItem(
            id: '$recitationCode#$surah',
            title: 'سورة $surahName',
            artist: reciterName,
            album: 'رُؤى — القرآن الكريم',
          ),
        ),
      );
      await _player.play();
    } on QuranAudioException catch (e) {
      _error = e.message;
      _playing = false;
    } catch (_) {
      _error = S.quranPlayFailed;
      _playing = false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

@override
  Future<void> playRange(
    String recitationCode, {
    required int surah,
    required String surahName,
    required String reciterName,
    required List<String> urls,
    required List<int> ayahs,
  }) async {
    if (urls.isEmpty || urls.length != ayahs.length) return;
    _loading = true;
    _error = null;
    _recitationCode = recitationCode;
    _surah = surah;
    _surahName = surahName;
    _reciterName = reciterName;
    _position = Duration.zero;
    _duration = null;
    _queueAyahs = List<int>.unmodifiable(ayahs);
    _queueIndex = 0;
    notifyListeners();
    try {
      await _player.setAudioSource(
        ConcatenatingAudioSource(
          children: <AudioSource>[
            for (int i = 0; i < urls.length; i++)
              AudioSource.uri(
                Uri.parse(urls[i]),
                tag: MediaItem(
                  id: '${urls[i]}#$i',
                  title: 'سورة $surahName — ${S.ayahWord} '
                      '${arabicNumber(ayahs[i])}',
                  artist: reciterName,
                  album: 'رؤى — القرآن الكريم',
                ),
              ),
          ],
        ),
      );
      await _player.play();
    } on QuranAudioException catch (e) {
      _error = e.message;
      _playing = false;
    } catch (_) {
      _error = S.quranPlayFailed;
      _playing = false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

@override
  Future<void> toggle() async {
    if (!hasTrack) return;
    if (_playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
  }

@override
  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

@override
  Future<void> stop() async {
    await _player.stop();
    _playing = false;
    _surah = null;
    _recitationCode = null;
    _position = Duration.zero;
    _queueAyahs = const <int>[];
    _queueIndex = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}

/// تنسيق مدة التشغيل: «12:34».
String formatAudioTime(Duration? duration) {
  if (duration == null) return '--:--';
  final int minutes = duration.inMinutes;
  final int seconds = duration.inSeconds.remainder(60);
  return '${arabicNumber(minutes)}:'
      '${arabicDigits(seconds.toString().padLeft(2, '0'))}';
}
