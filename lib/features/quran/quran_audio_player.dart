import 'dart:io';

import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import '../../core/strings.dart';
import 'quran_audio_source.dart';
import 'quran_downloads.dart';

/// فواصل السكوت بين الآيات في التلاوة المتتابعة.
///
/// «بمقدار الآية» محتاج معرفة مدة كل آية قبل تشغيلها، وده مش متاح مع البثّ
/// المقطّع؛ الفواصل الثابتة بتتحقق بسكوت حقيقي بين الملفات في قايمة التشغيل.
enum AyahGap {
  none('بدون فاصل', null),
  two('ثانيتان', Duration(seconds: 2)),
  five('خمس ثوانٍ', Duration(seconds: 5)),

  /// سكوت بمقدار الآية نفسها: بيتقاس بعد ما الآية تخلص، فبيتشغّل آية-آية
  /// بدل قايمة واحدة (القايمة بتتقدم لوحدها قبل ما نعرف الطول).
  ayah('بمقدار الآية', null);

  const AyahGap(this.labelAr, this.duration);

  final String labelAr;
  final Duration? duration;
}

/// الفاصل اللي بعد [current] في اللفة.
AyahGap nextAyahGap(AyahGap current) =>
    AyahGap.values[(current.index + 1) % AyahGap.values.length];

/// قايمة التشغيل مع سكوت بين الآيات: كل آية وبعدها سكوت [gap]، إلا الأخيرة.
///
/// السكوت بيتحط بين الملفات مش جوه الآية، فالصوت نفسه ما بيتغيّرش.
List<AudioSource> withAyahGaps(List<AudioSource> ayahs, Duration? gap) {
  if (gap == null || gap <= Duration.zero || ayahs.length < 2) return ayahs;
  final List<AudioSource> out = <AudioSource>[];
  for (int i = 0; i < ayahs.length; i++) {
    out.add(ayahs[i]);
    if (i != ayahs.length - 1) out.add(SilenceAudioSource(duration: gap));
  }
  return out;
}

/// سرعات التلاوة المسموح بها، بالترتيب اللي زرار السرعة بيلف بيه.
const List<double> kRecitationSpeeds = <double>[0.75, 1, 1.25, 1.5];

/// السرعة اللي بعد [current] في اللفة. أي قيمة مش في القايمة بترجع لأول
/// سرعة، فمفيش حالة الزرار يعلّق على قيمة غريبة.
double nextRecitationSpeed(double current) {
  final int at = kRecitationSpeeds.indexOf(current);
  if (at < 0) return kRecitationSpeeds.first;
  return kRecitationSpeeds[(at + 1) % kRecitationSpeeds.length];
}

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

  /// رقم السورة الشغالة، أو null لو مفيش تشغيل.
  int? get surah;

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

  /// سرعة التلاوة الحالية: ١ = عادي، وأقل منها أبطأ للحفظ.
  double get speed;

  /// تغيير السرعة (٠٫٧٥ / ١ / ١٫٢٥ / ١٫٥) — بيتطبّق على الشغّال فورًا.
  Future<void> setSpeed(double value);

  /// الفاصل الحالي بين الآيات في التشغيل المتتابع.
  AyahGap get ayahGap;

  /// تغيير الفاصل؛ بيتطبّق من التشغيل الجاي (القايمة بتتبني وقت التشغيل).
  Future<void> setAyahGap(AyahGap gap);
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
        if (_sequential) _afterAyahCompleted();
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
  List<String> _rangeUrls = const <String>[];
  bool _sequential = false;
  int _queueIndex = 0;

@override
  bool get playing => _playing;
  bool get loading => _loading;
@override
  Duration get position => _position;
@override
  Duration? get duration => _duration;
  String? get recitationCode => _recitationCode;
  @override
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
    _rangeUrls = List<String>.unmodifiable(urls);
    _queueIndex = 0;
    _sequential = _ayahGap == AyahGap.ayah;
    notifyListeners();
    if (_sequential) {
      await _playSequential(0);
      _loading = false;
      notifyListeners();
      return;
    }
    try {
      await _player.setAudioSources(
        withAyahGaps(
          <AudioSource>[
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
          _ayahGap.duration,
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
  AyahGap get ayahGap => _ayahGap;
  AyahGap _ayahGap = AyahGap.none;

  @override
  Future<void> setAyahGap(AyahGap gap) async {
    _ayahGap = gap;
    if (gap != AyahGap.ayah) _sequential = false;
    notifyListeners();
  }

  /// تشغيل آية واحدة من النطاق (وضع «بمقدار الآية»).
  Future<void> _playSequential(int i) async {
    if (i < 0 || i >= _rangeUrls.length) {
      _sequential = false;
      _playing = false;
      notifyListeners();
      return;
    }
    _queueIndex = i;
    try {
      await _player.setAudioSource(
        AudioSource.uri(
          Uri.parse(_rangeUrls[i]),
          tag: MediaItem(
            id: '${_rangeUrls[i]}#$i',
            title: 'سورة $_surahName — ${S.ayahWord} '
                '${arabicNumber(_queueAyahs[i])}',
            artist: _reciterName,
            album: 'رؤى — القرآن الكريم',
          ),
        ),
      );
      await _player.play();
    } catch (_) {
      _error = S.quranPlayFailed;
      _sequential = false;
      _playing = false;
      notifyListeners();
    }
  }

  /// بعد ما آية تخلص: سكوت بمقدارها، وبعدين اللي بعدها.
  Future<void> _afterAyahCompleted() async {
    if (!_sequential) return;
    final Duration played = _player.duration ??
        _duration ??
        const Duration(seconds: 3);
    final int next = _queueIndex + 1;
    if (next >= _rangeUrls.length) {
      _sequential = false;
      notifyListeners();
      return;
    }
    await Future<void>.delayed(played);
    if (!_sequential) return;
    await _playSequential(next);
  }

  @override
  double get speed => _speed;
  double _speed = 1;

  @override
  Future<void> setSpeed(double value) async {
    if (value <= 0) return;
    _speed = value;
    try {
      await _player.setSpeed(value);
    } catch (_) {
      // السرعة مش مدعومة على المنصة دي: بنسيب الصوت زي ما هو.
    }
    notifyListeners();
  }

@override
  Future<void> stop() async {
    await _player.stop();
    _playing = false;
    _surah = null;
    _recitationCode = null;
    _position = Duration.zero;
    _queueAyahs = const <int>[];
    _rangeUrls = const <String>[];
    _sequential = false;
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
