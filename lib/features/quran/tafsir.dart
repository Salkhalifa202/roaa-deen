import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// تفسير واحد متاح في نافذة الآية.
///
/// الأسماء هنا هي أسماء الكتب نفسها، والمعرّفات من واجهة Quran.com:
///   GET https://api.quran.com/api/v4/tafsirs/{id}/by_ayah/{surah}:{ayah}
/// الخمسة كلها عربية وكاملة (اتأكدنا إن مش مختصرة) وقت ما اتبنت الشاشة.
class TafsirEdition {
  const TafsirEdition({
    required this.id,
    required this.label,
    required this.resourceName,
  });

  final int id;
  final String label;
  final String resourceName;
}

const List<TafsirEdition> tafsirEditions = <TafsirEdition>[
  TafsirEdition(id: 16, label: 'التفسير الميسر', resourceName: 'المیسر'),
  TafsirEdition(id: 91, label: 'تفسير السعدي', resourceName: 'Arabic Saddi Tafseer'),
  TafsirEdition(id: 14, label: 'تفسير ابن كثير', resourceName: 'ابن كثير'),
  TafsirEdition(id: 90, label: 'تفسير القرطبي', resourceName: 'Arabic Qurtubi Tafseer'),
  TafsirEdition(id: 15, label: 'تفسير الطبري', resourceName: 'الطبري'),
];

/// التفسير مش متاح دلوقتي (شبكة أو رد غير مفهوم).
class TafsirUnavailable implements Exception {
  const TafsirUnavailable();
}

/// تفسير آية واحدة: بيقرا من النت مرة واحدة، وبعدها من الملف على الجهاز.
///
/// كل آية بتتحفظ لوحدها لكل تفسير، فإعادة الفتح مش بتنزّل تاني.
class TafsirRepository {
  TafsirRepository({HttpClient? client})
      : _client = client ?? HttpClient(),
        _testTexts = null,
        _testUnavailable = false;

  /// نسخة للاختبارات والصور: نصوص جاهزة بدون شبكة.
  TafsirRepository.forTest(Map<String, String> texts, {bool unavailable = false})
      : _client = HttpClient(),
        _testTexts = texts,
        _testUnavailable = unavailable;

  static const String _base = 'https://api.quran.com/api/v4/tafsirs';

  final HttpClient _client;
  final Map<String, String> _memory = <String, String>{};
  final Map<String, String>? _testTexts;
  final bool _testUnavailable;
  Directory? _dir;

  String _key(TafsirEdition edition, int surah, int ayah) =>
      '${edition.id}_${surah}_$ayah';

  Future<Directory> _storage() async {
    final Directory? cached = _dir;
    if (cached != null) return cached;
    final Directory base = await getApplicationSupportDirectory();
    final Directory dir = Directory('${base.path}/tafsir');
    if (!await dir.exists()) await dir.create(recursive: true);
    _dir = dir;
    return dir;
  }

  /// نص التفسير، أو null لو الآية مالهاش نص في التفسير المختار.
  Future<String?> load(TafsirEdition edition, int surah, int ayah) async {
    final String key = _key(edition, surah, ayah);
    final Map<String, String>? canned = _testTexts;
    if (canned != null) {
      if (_testUnavailable) throw const TafsirUnavailable();
      return canned[key];
    }
    final String? inMemory = _memory[key];
    if (inMemory != null) return inMemory.isEmpty ? null : inMemory;

    try {
      final Directory dir = await _storage();
      final File file = File('${dir.path}/$key.txt');
      if (await file.exists()) {
        final String saved = await file.readAsString();
        _memory[key] = saved;
        return saved.isEmpty ? null : saved;
      }
    } catch (_) {
      // مساحة التخزين مش متاحة: بنكمل من الشبكة.
    }

    final String html = await _fetch(edition, surah, ayah);
    final String plain = stripHtml(html);
    _memory[key] = plain;
    try {
      final Directory dir = await _storage();
      await File('${dir.path}/$key.txt').writeAsString(plain, flush: true);
    } catch (_) {
      // الكاش اختياري؛ النص وصل خلاص.
    }
    return plain.isEmpty ? null : plain;
  }

  Future<String> _fetch(TafsirEdition edition, int surah, int ayah) async {
    try {
      final Uri url = Uri.parse('$_base/${edition.id}/by_ayah/$surah:$ayah');
      final HttpClientRequest request = await _client.getUrl(url);
      request.headers.set(HttpHeaders.userAgentHeader, 'roaa-deen');
      final HttpClientResponse response = await request.close();
      if (response.statusCode != 200) throw const TafsirUnavailable();
      final String body = await response.transform(utf8.decoder).join();
      final Object? decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) throw const TafsirUnavailable();
      final Object? tafsir = decoded['tafsir'];
      if (tafsir is! Map<String, dynamic>) throw const TafsirUnavailable();
      final Object? text = tafsir['text'];
      return text is String ? text : '';
    } catch (error) {
      if (error is TafsirUnavailable) rethrow;
      throw const TafsirUnavailable();
    }
  }

  /// تحويل HTML التفسير إلى فقرات نصية عادية.
  ///
  /// النصوص دي طويلة، فلازم الفقرات تفضل مفصولة بدل ما تطلع كتلة واحدة.
  static String stripHtml(String html) {
    String text = html
        .replaceAll(RegExp(r'<\s*(p|div|br|li|h[1-6])\s*/?>', caseSensitive: false), '\n\n')
        .replaceAll(RegExp(r'</\s*(p|div|li|h[1-6])\s*>', caseSensitive: false), '\n\n');
    text = text.replaceAll(RegExp(r'<[^>]*>'), '');
    const Map<String, String> entities = <String, String>{
      '&nbsp;': ' ',
      '&amp;': '&',
      '&lt;': '<',
      '&gt;': '>',
      '&quot;': '"',
      '&#39;': "'",
      '&apos;': "'",
    };
    entities.forEach((String from, String to) {
      text = text.replaceAll(from, to);
    });
    text = text.replaceAll('\r\n', '\n');
    final List<String> lines = text
        .split('\n')
        .map((String line) => line.replaceAll(RegExp(r'[ \t]+'), ' ').trim())
        .toList();
    text = lines.join('\n');
    text = text.replaceAll(RegExp(r'\n{3,}'), '\n\n');
    return text.trim();
  }
}
