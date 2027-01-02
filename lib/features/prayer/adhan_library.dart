import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' show sha256;
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'adhan_sounds.dart';

/// حالة تحميل الفهرس.
enum AdhanLibraryState { idle, loading, ready, failed }

/// مكتبة الأذان عن بعد: الفهرس في مستودع roaa-audio، والملفات في نفس المستودع.
///
/// القاعدة: التطبيق ما بيضمّنش أي تسجيل أذان. اللي بيتنزّل بيتحفظ في مساحة
/// التطبيق الخاصة بعد التحقق من الحجم والبصمة، وأي إدخال تالف في الفهرس
/// بيتخطّى بدل ما يوقّع الشاشة.
class AdhanLibrary extends ChangeNotifier {
  AdhanLibrary({HttpClient? client}) : _client = client ?? HttpClient();

  static AdhanLibrary instance = AdhanLibrary();

  /// نسخة جاهزة للاختبارات والصور: حالة وفهرس بدون شبكة.
  AdhanLibrary.forTest({
    required List<AdhanSound> sounds,
    AdhanLibraryState state = AdhanLibraryState.ready,
    String? error,
    Set<String> downloaded = const <String>{},
    List<AdhanSound> manifestSounds = const <AdhanSound>[],
    bool offlineForTest = false,
  }) : _client = HttpClient() {
    _offlineForTest = offlineForTest;
    _state = state;
    _error = error;
    _sounds = sounds;
    _downloaded.addAll(downloaded);
    for (final AdhanSound sound in manifestSounds) {
      _manifest[sound.id] = sound;
    }
  }

  /// بصمة الفهرس المثبّتة. أي تغيير في الفهرس لازم يتغيّر معاه الرقم ده
  /// في كوميت مقصود، وإلا الأذان ما بيتحمّلش خالص.
  static const String indexSha256 =
      '0428b2ba6e0da170c50f6e9b13bf08ce2829aa225603191117bad7a550d08d9b';

  static const String indexUrl =
      'https://raw.githubusercontent.com/Salkhalifa202/roaa-audio/main/index.json';
  static const String baseUrl =
      'https://raw.githubusercontent.com/Salkhalifa202/roaa-audio/main/';

  /// سقف حجم الملف الواحد: أي إدخال أكبر بيتخطّى.
  static const int maxBytes = 25 * 1024 * 1024;

  final HttpClient _client;
  bool _offlineForTest = false;

  AdhanLibraryState _state = AdhanLibraryState.idle;
  String? _error;
  List<AdhanSound> _sounds = <AdhanSound>[];
  final Set<String> _downloaded = <String>{};

  /// اللي في المانيفست: كل تسجيل متنزّل، سواء كان لسه في الفهرس أو اختفى.
  final Map<String, AdhanSound> _manifest = <String, AdhanSound>{};
  final Map<String, double> _progress = <String, double>{};
  final Map<String, String> _downloadErrors = <String, String>{};
  Directory? _dir;

  AdhanLibraryState get state => _state;
  String? get error => _error;
  List<AdhanSound> get sounds => List<AdhanSound>.unmodifiable(_sounds);

  /// اللي متنزّل واختفى من الفهرس: بيفضل شغّال، وبيتعرض إنه مش في المكتبة.
  List<AdhanSound> get orphaned {
    final Set<String> ids =
        _sounds.map((AdhanSound sound) => sound.id).toSet();
    return _manifest.values
        .where((AdhanSound sound) => !ids.contains(sound.id))
        .toList();
  }

  /// إدخال متنزّل مش موجود في الفهرس الحالي. لو الفهرس نفسه مش متاح،
  /// ده مش «اختفى» — ده فهرس مش متاح، والصف بيفضل زي ما هو.
  bool isOrphan(AdhanSound sound) =>
      _state == AdhanLibraryState.ready &&
      _downloaded.contains(sound.id) &&
      !_sounds.any((AdhanSound other) => other.id == sound.id);

  bool isDownloaded(AdhanSound sound) => _downloaded.contains(sound.id);
  double? progressOf(AdhanSound sound) => _progress[sound.id];
  String? errorOf(AdhanSound sound) => _downloadErrors[sound.id];

  /// كل الأصوات المتاحة: نغمة الجهاز، ملف من الجهاز، وبعدين المكتبة.
  List<AdhanSound> get allSounds => <AdhanSound>[
        deviceTone,
        localSound,
        // المضمّن في التطبيق دايماً موجود، حتى من غير نت.
        ...bundledAdhanSounds,
        ..._sounds.where((AdhanSound s) => !bundledAdhanIds.contains(s.id)),
        // اللي متنزّل واختفى من الفهرس بيفضل في القايمة: الملف على الجهاز.
        ...orphaned,
      ];

  Future<Directory> _storage() async {
    final Directory? cached = _dir;
    if (cached != null) return cached;
    final Directory base = await getApplicationSupportDirectory();
    final Directory dir = Directory('${base.path}/adhan_library');
    if (!await dir.exists()) await dir.create(recursive: true);
    _dir = dir;
    return dir;
  }

  File _manifestFile(Directory dir) => File('${dir.path}/manifest.json');

  /// بيقرا الفهرس من المستودع. بيتنادى كل مرة شاشة الإعدادات تفتح.
  Future<void> refresh() async {
    // في الاختبارات والصور مفيش شبكة: الحالة بتبقى زي ما اتحقنت.
    if (_offlineForTest) return;
    _state = AdhanLibraryState.loading;
    _error = null;
    notifyListeners();
    try {
      final String body = await _fetchText(indexUrl);
      // الفهرس هو اللي بيحدد أي ملفات أذان ومواقعها وبصماتها، وهو بيتحمّل
      // من نفس المسار غير الموثّق. تثبيت بصمته في التطبيق هو اللي بيمنع
      // أي حد يقدر يكتب في المستودع من إنه يغيّر صوت الأذان عند الناس.
      final String digest = sha256.convert(utf8.encode(body)).toString();
      if (digest != indexSha256) {
        throw StateError('بصمة فهرس الأذان غير مطابقة');
      }
      final Object? decoded = jsonDecode(body);
      final List<AdhanSound> parsed = <AdhanSound>[];
      if (decoded is Map<String, dynamic> && decoded['sounds'] is List) {
        for (final Object? item in decoded['sounds'] as List<Object?>) {
          final AdhanSound? sound = AdhanSound.fromLibrary(item);
          if (sound != null) parsed.add(sound);
        }
      }
      _sounds = parsed;
      await _loadManifest();
      _state = AdhanLibraryState.ready;
    } catch (_) {
      // فشل الشبكة أو فهرس مش مفهوم: بنقولها بصراحة ونفضل على المتنزّل.
      _state = AdhanLibraryState.failed;
      _error = libraryFailed;
      await _loadManifest();
    }
    notifyListeners();
  }

  Future<String> _fetchText(String url) async {
    final HttpClientRequest request = await _client.getUrl(Uri.parse(url));
    final HttpClientResponse response = await request.close();
    if (response.statusCode != 200) {
      throw HttpException('HTTP ${response.statusCode}');
    }
    return response.transform(utf8.decoder).join();
  }

  Future<void> _loadManifest() async {
    _downloaded.clear();
    _manifest.clear();
    try {
      final Directory dir = await _storage();
      final File manifest = _manifestFile(dir);
      if (!await manifest.exists()) return;
      final Object? decoded = jsonDecode(await manifest.readAsString());
      if (decoded is! List) return;
      for (final Object? item in decoded) {
        final AdhanSound? sound = AdhanSound.fromLibrary(item);
        if (sound == null) continue;
        final File file = File('${dir.path}/${sound.fileName}');
        if (await file.exists()) {
          _downloaded.add(sound.id);
          _manifest[sound.id] = sound;
        }
      }
    } catch (_) {
      // مانيفست تالف: بنتجاهله، والملفات نفسها مش بتتمسح.
    }
  }

  Future<void> _saveManifest() async {
    try {
      final Directory dir = await _storage();
      final Map<String, AdhanSound> known = <String, AdhanSound>{
        for (final AdhanSound sound in _sounds) sound.id: sound,
        ..._manifest,
      };
      final List<Map<String, Object?>> rows = <Map<String, Object?>>[
        for (final String id in _downloaded)
          if (known[id] != null) known[id]!.toLibraryMap(),
      ];
      await _manifestFile(dir)
          .writeAsString(jsonEncode(rows), flush: true);
    } catch (_) {}
  }

  /// بينزّل الملف ويتحقق من الحجم والبصمة قبل ما يعتمده.
  Future<bool> download(AdhanSound sound) async {
    if (!sound.remote) return false;
    final int? bytes = sound.bytes;
    final String? digest = sound.sha256;
    if (bytes == null || digest == null || sound.fileName.isEmpty) {
      _downloadErrors[sound.id] = libraryBadEntry;
      notifyListeners();
      return false;
    }
    if (bytes > maxBytes) {
      _downloadErrors[sound.id] = libraryTooBig;
      notifyListeners();
      return false;
    }
    _downloadErrors.remove(sound.id);
    _progress[sound.id] = 0;
    notifyListeners();

    final Directory dir = await _storage();
    final File target = File('${dir.path}/${sound.fileName}');
    final File part = File('${target.path}.part');
    IOSink? sink;
    try {
      final HttpClientRequest request =
          await _client.getUrl(Uri.parse('$baseUrl${sound.fileName}'));
      final HttpClientResponse response = await request.close();
      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode}');
      }
      sink = part.openWrite();
      final _DigestSink digester = _DigestSink();
      int received = 0;
      await for (final List<int> chunk in response) {
        received += chunk.length;
        if (received > maxBytes) throw const FormatException('too big');
        digester.add(chunk);
        sink.add(chunk);
        _progress[sound.id] = bytes == 0 ? 0 : received / bytes;
        notifyListeners();
      }
      await sink.flush();
      await sink.close();
      sink = null;

      final String actual = digester.close();
      final int size = await part.length();
      if (size != bytes || actual != digest) {
        await part.delete();
        _progress.remove(sound.id);
        _downloadErrors[sound.id] = libraryBadFile;
        notifyListeners();
        return false;
      }
      if (await target.exists()) await target.delete();
      await part.rename(target.path);
      _downloaded.add(sound.id);
      _progress.remove(sound.id);
      await _saveManifest();
      notifyListeners();
      return true;
    } catch (_) {
      try {
        await sink?.close();
      } catch (_) {}
      if (await part.exists()) await part.delete();
      _progress.remove(sound.id);
      _downloadErrors[sound.id] = libraryDownloadFailed;
      notifyListeners();
      return false;
    }
  }

  Future<void> delete(AdhanSound sound) async {
    try {
      final Directory dir = await _storage();
      final File file = File('${dir.path}/${sound.fileName}');
      if (await file.exists()) await file.delete();
    } catch (_) {}
    _downloaded.remove(sound.id);
    _manifest.remove(sound.id);
    await _saveManifest();
    notifyListeners();
  }

  /// مسار الملف المتنزّل، أو null لو مش موجود.
  Future<String?> localPath(AdhanSound sound) async {
    if (!sound.remote || !_downloaded.contains(sound.id)) return null;
    final Directory dir = await _storage();
    final File file = File('${dir.path}/${sound.fileName}');
    return await file.exists() ? file.path : null;
  }
}

/// تجميع البصمة أثناء التنزيل بدل قراءة الملف كله في الذاكرة.
class _DigestSink {
  final _Builder _builder = _Builder();
  void add(List<int> chunk) => _builder.add(chunk);
  String close() => sha256.convert(_builder.takeBytes()).toString();
}

class _Builder {
  final List<int> _bytes = <int>[];
  void add(List<int> chunk) => _bytes.addAll(chunk);
  List<int> takeBytes() => _bytes;
}

const String libraryFailed =
    'تعذّر الاتصال بمكتبة الأصوات حالياً — الملفات المحمّلة ونغمة الجهاز تعمل كالمعتاد';
const String libraryBadEntry = 'إدخال المكتبة ناقص، فلا يمكن تنزيله.';
const String libraryTooBig = 'الملف أكبر من الحد المسموح.';
const String libraryBadFile = 'الملف المنزّل لا يطابق الفهرس — رُفض.';
const String libraryDownloadFailed = 'توقف التنزيل — أعد المحاولة.';
const String libraryDownload = 'تنزيل التسجيل';
const String libraryDelete = 'مسح التنزيل';
const String libraryOrphan = 'غير موجود في المكتبة حالياً — الملف عندك ويعمل.';
