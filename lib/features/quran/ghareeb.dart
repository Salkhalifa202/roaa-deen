import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, ByteData, rootBundle;

/// كلمة غريبة في آية، ومعناها كما في «السراج في بيان غريب القرآن».
class GhareebEntry {
  const GhareebEntry({
    required this.surah,
    required this.ayah,
    required this.word,
    required this.text,
  });

  final int surah;
  final int ayah;
  final String word;
  final String text;
}

/// غريب القرآن: كلمات مختارة بتفسير معناها، من كتاب واحد منسوب باسمه.
///
/// المصدر: «السراج في بيان غريب القرآن» لمحمد بن عبد العزيز الخضيري،
/// وكل كلمة في التطبيق مكتوب جنبها رقم الآية اللي هي منها.
class GhareebContent {
  const GhareebContent._(this.source, this.entries);

  final String source;
  final Map<String, List<GhareebEntry>> entries;

  static const String assetPath = 'assets/data/ghareeb.json';
  static GhareebContent? _instance;

  static String _key(int surah, int ayah) => '$surah:$ayah';

  static Future<GhareebContent> load([AssetBundle? bundle]) async {
    if (_instance != null) return _instance!;
    final AssetBundle from = bundle ?? rootBundle;
    final ByteData data = await from.load(assetPath);
    final Object? decoded = jsonDecode(
      utf8.decode(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      ),
    );
    final Map<String, List<GhareebEntry>> map = <String, List<GhareebEntry>>{};
    String source = '';
    if (decoded is Map) {
      source = (decoded['source'] as String? ?? '').trim();
      final Object? raw = decoded['entries'];
      if (raw is List) {
        for (final Object? item in raw) {
          if (item is! Map) continue;
          final int surah = (item['s'] as num?)?.toInt() ?? 0;
          final int ayah = (item['a'] as num?)?.toInt() ?? 0;
          final String word = (item['w'] as String? ?? '').trim();
          final String text = (item['t'] as String? ?? '').trim();
          if (surah < 1 || ayah < 1 || word.isEmpty || text.isEmpty) continue;
          (map[_key(surah, ayah)] ??= <GhareebEntry>[]).add(
            GhareebEntry(surah: surah, ayah: ayah, word: word, text: text),
          );
        }
      }
    }
    _instance = GhareebContent._(source, map);
    return _instance!;
  }

  /// كلمات الآية الغريبة، أو قائمة فاضية لو مفيش لها مدخل في الكتاب.
  List<GhareebEntry> forAyah(int surah, int ayah) =>
      entries[_key(surah, ayah)] ?? const <GhareebEntry>[];

  int get entryCount =>
      entries.values.fold(0, (int sum, List<GhareebEntry> l) => sum + l.length);
}
