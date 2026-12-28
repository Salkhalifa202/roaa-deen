import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart' show sha256;
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'quran_audio_source.dart';

/// حالة تنزيل سورة واحدة.
enum SurahDownloadState { idle, downloading, done, failed }

/// مهمة تنزيل واحدة.
class SurahDownload {
  const SurahDownload({
    this.state = SurahDownloadState.idle,
    this.received = 0,
    this.total,
    this.error,
    this.resuming = false,
  });

  final SurahDownloadState state;
  final int received;
  final int? total;
  final String? error;
  final bool resuming;

  double? get progress {
    final int? size = total;
    if (size == null || size <= 0) return null;
    return (received / size).clamp(0.0, 1.0);
  }

  SurahDownload copyWith({
    SurahDownloadState? state,
    int? received,
    int? total,
    String? error,
    bool? resuming,
  }) {
    return SurahDownload(
      state: state ?? this.state,
      received: received ?? this.received,
      total: total ?? this.total,
      error: error,
      resuming: resuming ?? this.resuming,
    );
  }
}

/// مكان التلاوات على الجهاز: مجلد التطبيق الخاص، من غير أي إذن ملفات.
class QuranAudioStorage {
  QuranAudioStorage(this.root);

  final Directory root;

  String _slug(String recitationCode) =>
      recitationCode.replaceAll('/', '-');

  Directory folderFor(String recitationCode) =>
      Directory('${root.path}/${_slug(recitationCode)}');

  File fileFor(String recitationCode, int surah) =>
      File('${folderFor(recitationCode).path}/${_name(surah)}.mp3');

  File partFor(String recitationCode, int surah) =>
      File('${folderFor(recitationCode).path}/${_name(surah)}.part');

  String _name(int surah) => surah.toString().padLeft(3, '0');

  Future<bool> isDownloaded(String recitationCode, int surah) async =>
      fileFor(recitationCode, surah).exists();

  Future<int> storedBytes(String recitationCode) async {
    final Directory folder = folderFor(recitationCode);
    if (!await folder.exists()) return 0;
    int total = 0;
    await for (final FileSystemEntity entity in folder.list()) {
      if (entity is File && entity.path.endsWith('.mp3')) {
        total += await entity.length();
      }
    }
    return total;
  }

  /// السور المتاحة أوفلاين لهذه التلاوة.
  Future<Set<int>> downloadedSurahs(String recitationCode) async {
    final Directory folder = folderFor(recitationCode);
    if (!await folder.exists()) return <int>{};
    final Set<int> result = <int>{};
    await for (final FileSystemEntity entity in folder.list()) {
      if (entity is! File) continue;
      final String name = entity.path.split('/').last;
      if (!name.endsWith('.mp3')) continue;
      final int? number = int.tryParse(name.substring(0, name.length - 4));
      if (number != null) result.add(number);
    }
    return result;
  }

  Future<void> delete(String recitationCode, int surah) async {
    for (final File file in <File>[
      fileFor(recitationCode, surah),
      partFor(recitationCode, surah),
    ]) {
      if (await file.exists()) await file.delete();
    }
  }
}

/// مدير التنزيل: تقدّم، إلغاء، استكمال، وتحقق من السلامة.
class QuranDownloads extends ChangeNotifier {
  QuranDownloads({required this.source, required this.storage});

  final QuranAudioSource source;
  final QuranAudioStorage storage;

  final Map<String, SurahDownload> _tasks = <String, SurahDownload>{};
  final Map<String, bool> _cancelled = <String, bool>{};

  String _key(String recitationCode, int surah) => '$recitationCode#$surah';

  SurahDownload taskFor(String recitationCode, int surah) =>
      _tasks[_key(recitationCode, surah)] ?? const SurahDownload();

  /// الحجم اللي هيتنزّل، قبل ما المستخدم يوافق: من الـAPI، وإلا من السيرفر.
  Future<int?> sizeFor(String recitationCode, int surah) async {
    try {
      final SurahAudioFile file = await source.surahFile(recitationCode, surah);
      return file.bytes ?? await source.remoteSize(file.url);
    } catch (_) {
      return null;
    }
  }

  /// يبدأ التنزيل (أو يكمّل من مكانه لو فيه ملف ناقص).
  Future<void> start(String recitationCode, int surah) async {
    final String key = _key(recitationCode, surah);
    if (_tasks[key]?.state == SurahDownloadState.downloading) return;
    _cancelled[key] = false;
    _set(key, const SurahDownload(state: SurahDownloadState.downloading));

    final Directory folder = storage.folderFor(recitationCode);
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    final File part = storage.partFor(recitationCode, surah);
    final int existing = await part.exists() ? await part.length() : 0;

    IOSink? sink;
    AudioDownloadStream? open;
    try {
      final SurahAudioFile file =
          await source.surahFile(recitationCode, surah);
      open = await source.open(file.url, fromByte: existing);
      final int startAt = open.resumed ? existing : 0;
      final IOSink out = part.openWrite(
        mode: startAt > 0 ? FileMode.append : FileMode.write,
      );
      sink = out;

      int received = startAt;
      _set(
        key,
        SurahDownload(
          state: SurahDownloadState.downloading,
          received: received,
          total: open.totalBytes,
          resuming: startAt > 0,
        ),
      );

      await for (final List<int> chunk in open.stream) {
        if (_cancelled[key] == true) {
          throw const _Cancelled();
        }
        out.add(chunk);
        received += chunk.length;
        _set(
          key,
          SurahDownload(
            state: SurahDownloadState.downloading,
            received: received,
            total: open.totalBytes,
            resuming: startAt > 0,
          ),
        );
      }
      await out.flush();
      await out.close();
      sink = null;

      if (file.sha256 != null && file.sha256!.isNotEmpty) {
        final String digest =
            sha256.convert(await part.readAsBytes()).toString();
        if (digest != file.sha256) {
          await part.delete();
          throw const QuranAudioException('الملف اللي اتنزّل مش مطابق للبصمة');
        }
      }
      await part.rename(storage.fileFor(recitationCode, surah).path);
      _set(key, const SurahDownload(state: SurahDownloadState.done));
    } on _Cancelled {
      await sink?.flush();
      await sink?.close();
      sink = null;
      if (await part.exists()) await part.delete();
      _set(key, const SurahDownload());
    } catch (error) {
      await sink?.flush();
      await sink?.close();
      // الملف الناقص بيفضل مكانه عشان التنزيل يكمّل منه بعدين.
      _set(
        key,
        SurahDownload(
          state: SurahDownloadState.failed,
          error: error is QuranAudioException ? error.message : 'التنزيل فشل',
          received: await part.exists() ? await part.length() : 0,
        ),
      );
    } finally {
      open?.close?.call();
    }
  }

  void cancel(String recitationCode, int surah) {
    _cancelled[_key(recitationCode, surah)] = true;
  }

  Future<void> delete(String recitationCode, int surah) async {
    await storage.delete(recitationCode, surah);
    _tasks.remove(_key(recitationCode, surah));
    notifyListeners();
  }

  void _set(String key, SurahDownload value) {
    _tasks[key] = value;
    notifyListeners();
  }
}

class _Cancelled implements Exception {
  const _Cancelled();
}

/// مجلد التلاوات جوه مساحة التطبيق الخاصة (بيتمسح مع إلغاء التثبيت، ومش
/// محتاج أي صلاحية تخزين).
Future<QuranAudioStorage> openQuranAudioStorage() async {
  final Directory base = await getApplicationSupportDirectory();
  final Directory dir = Directory('${base.path}/quran_audio');
  if (!await dir.exists()) {
    await dir.create(recursive: true);
  }
  return QuranAudioStorage(dir);
}
