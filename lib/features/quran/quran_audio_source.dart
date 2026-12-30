import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// ملف صوت سورة واحدة كما يقدّمه مزوّد التلاوات.
class SurahAudioFile {
  const SurahAudioFile({
    required this.url,
    this.bytes,
    this.sha256,
    this.durationMs,
  });

  final String url;
  final int? bytes;
  final String? sha256;
  final int? durationMs;
}

/// مصدر التلاوات. الواجهة دي موجودة عشان التنزيل يتجرّب من غير شبكة.
abstract class QuranAudioSource {
  /// رابط ملف السورة وحجمه إن كان معروفًا.
  Future<SurahAudioFile> surahFile(String recitationCode, int surah);

  /// حجم الملف من السيرفر (HEAD) لو الـAPI ما رجّعش الحجم.
  Future<int?> remoteSize(String url);

  /// يفتح الملف للتنزيل، ويكمّل من [fromByte] لو السيرفر بيدعم Range.
  Future<AudioDownloadStream> open(String url, {int fromByte = 0});
}

/// ستريم تنزيل مفتوح: الحجم الكلي (لو معروف) وستريم البايتات.
class AudioDownloadStream {
  AudioDownloadStream({
    required this.totalBytes,
    required this.stream,
    required this.resumed,
    this.close,
  });

  final int? totalBytes;
  final Stream<List<int>> stream;

  /// هل السيرفر رجّع باقي الملف من النقطة اللي طلبناها؟
  final bool resumed;
  final void Function()? close;
}

/// عميل MP3Quran API (الإصدار الرابع) — بدون مفتاح، قراءة فقط.
class Mp3QuranApi implements QuranAudioSource {
  Mp3QuranApi({HttpClient? client}) : _client = client ?? HttpClient();

  static const String apiBase = 'https://api.mp3quran.net/v4';

  final HttpClient _client;

  Future<Map<String, dynamic>> _getJson(String url) async {
    final HttpClientRequest request = await _client.getUrl(Uri.parse(url));
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    final HttpClientResponse response = await request.close();
    final String body = await response.transform(utf8.decoder).join();
    if (response.statusCode != 200) {
      throw QuranAudioException('HTTP ${response.statusCode}');
    }
    return (jsonDecode(body) as Map).cast<String, dynamic>();
  }

  @override
  Future<SurahAudioFile> surahFile(String recitationCode, int surah) async {
    final Map<String, dynamic> json =
        await _getJson('$apiBase/recitations/$recitationCode/surahs/$surah');
    final Map<String, dynamic> data = (json['data'] as Map).cast<String, dynamic>();
    final Map<String, dynamic> files =
        (data['files'] as Map? ?? const <String, dynamic>{})
            .cast<String, dynamic>();
    final Map<String, dynamic> original =
        (files['original'] as Map? ?? const <String, dynamic>{})
            .cast<String, dynamic>();
    final String? url = original['url']?.toString();
    if (url == null || url.isEmpty) {
      throw const QuranAudioException('لا يوجد ملف صوت لهذه السورة في هذه التلاوة');
    }
    return SurahAudioFile(
      url: url,
      bytes: (original['bytes'] as num?)?.toInt(),
      sha256: original['sha256']?.toString(),
      durationMs: (data['duration_ms'] as num?)?.toInt(),
    );
  }

  @override
  Future<int?> remoteSize(String url) async {
    try {
      final HttpClientRequest request =
          await _client.headUrl(Uri.parse(url));
      final HttpClientResponse response = await request.close();
      await response.drain<void>();
      final int length = response.contentLength;
      return length > 0 ? length : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<AudioDownloadStream> open(String url, {int fromByte = 0}) async {
    final HttpClientRequest request = await _client.getUrl(Uri.parse(url));
    if (fromByte > 0) {
      request.headers.set(HttpHeaders.rangeHeader, 'bytes=$fromByte-');
    }
    final HttpClientResponse response = await request.close();
    if (response.statusCode != 200 && response.statusCode != 206) {
      throw QuranAudioException('HTTP ${response.statusCode}');
    }
    final bool resumed = fromByte > 0 && response.statusCode == 206;
    final int length = response.contentLength;
    final int? total = length > 0
        ? (resumed ? fromByte + length : length)
        : null;
    return AudioDownloadStream(
      totalBytes: total,
      stream: response,
      resumed: resumed,
      close: () => _client.close(force: true),
    );
  }
}

class QuranAudioException implements Exception {
  const QuranAudioException(this.message);
  final String message;
  @override
  String toString() => message;
}
