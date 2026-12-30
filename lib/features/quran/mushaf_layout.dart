import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

/// كلمة في سطر مصحف: نصها، ورقم الآية لو كانت آخر كلمة فيها.
class MushafWord {
  const MushafWord({required this.text, this.ayah});

  final String text;

  /// رقم الآية اللي بتنتهي عند الكلمة دي (في نهاية الآية فقط).
  final int? ayah;

  static MushafWord? fromJson(Object? raw) {
    if (raw is String) {
      final String t = raw.trim();
      return t.isEmpty ? null : MushafWord(text: t);
    }
    if (raw is! Map) return null;
    final String text = (raw['t'] as String? ?? raw['text'] as String? ?? '').trim();
    if (text.isEmpty) return null;
    final int? ayah = (raw['a'] as num?)?.toInt() ?? (raw['ayah'] as num?)?.toInt();
    return MushafWord(text: text, ayah: ayah);
  }
}

/// سطر واحد في صفحة مطبوعة.
class MushafLine {
  const MushafLine({
    required this.words,
    required this.centered,
    this.type = 'ayah',
    this.surahNumber,
  });

  final List<MushafWord> words;

  /// سطر الترويسة أو البسملة: بيتوسّط بدل ما يتمدّد.
  final bool centered;

  /// نوع السطر: `ayah` عادي، أو `surah_name` ترويسة سورة، أو `basmallah`.
  /// الترويسة والبسملة ليهم مكانهم جوه الصفحة، مش أول صفحة من السورة.
  final String type;

  /// رقم السورة لسطر الترويسة.
  final int? surahNumber;

  bool get isSurahName => type == 'surah_name';

  bool get isBasmallah => type == 'basmallah';

  /// صيغة مختصرة: السطر إما قايمة كلمات، أو كائن `{"c":1,"w":[...]}`
  /// للسطر المتوسّط (بسملة/ترويسة)، والكلمة إما نص أو `[نص, رقم الآية]`.
  static MushafLine? fromCompact(Object? raw) {
    bool centered = false;
    String type = 'ayah';
    int? surahNumber;
    Object? wordsRaw = raw;
    if (raw is Map) {
      centered = (raw['c'] as num?)?.toInt() == 1;
      final String? rawType = (raw['t'] as String?)?.trim();
      if (rawType != null && rawType.isNotEmpty) type = rawType;
      surahNumber = (raw['s'] as num?)?.toInt();
      wordsRaw = raw['w'];
    }
    if (wordsRaw is! List) return null;
    final List<MushafWord> words = <MushafWord>[];
    for (final Object? item in wordsRaw) {
      if (item is String) {
        final String t = item.trim();
        if (t.isNotEmpty) words.add(MushafWord(text: t));
      } else if (item is List && item.isNotEmpty) {
        final String t = (item.first as String? ?? '').trim();
        if (t.isEmpty) continue;
        final int? ayah = item.length > 1 ? (item[1] as num?)?.toInt() : null;
        words.add(MushafWord(text: t, ayah: ayah));
      }
    }
    return MushafLine(
      words: words,
      centered: centered,
      type: type,
      surahNumber: surahNumber,
    );
  }

  static MushafLine? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final Object? words = raw['words'] ?? raw['w'];
    if (words is! List) return null;
    final List<MushafWord> parsed = <MushafWord>[
      for (final Object? w in words)
        if (MushafWord.fromJson(w) != null) MushafWord.fromJson(w)!,
    ];
    if (parsed.isEmpty) return null;
    return MushafLine(
      words: parsed,
      centered: (raw['centered'] as bool?) ?? false,
    );
  }
}

/// صفحة من تخطيط مصحف مطبوع: ٦٠٤ صفحة، ١٥ سطرًا في الصفحة.
class MushafPage {
  const MushafPage({required this.number, required this.lines});

  final int number;
  final List<MushafLine> lines;

  /// أرقام الآيات اللي على الصفحة، بترتيب ظهورها.
  List<int> get ayahs => <int>[
    for (final MushafLine line in lines)
      for (final MushafWord word in line.words)
        if (word.ayah != null) word.ayah!,
  ];
}

/// تخطيط المصحف: بيانات مواضع الكلمات في الصفحات المطبوعة.
///
/// الملف `assets/quran/mushaf_layout.json` مش موجود في الشجرة لحد ما
/// يتنزّل من QUL ويتحوّل. التطبيق بيشتغل من غيره (تجميع بالصفحات من فهرس
/// التنقّل)، ولما الملف يتحطّ بيتحوّل القارئ لتخطيط الصفحات تلقائيًا.
class MushafLayout {
  const MushafLayout({
    required this.pages,
    required this.source,
    required this.licence,
    required this.linesPerPage,
  });

  final Map<int, MushafPage> pages;
  final String source;
  final String licence;
  final int linesPerPage;

  static const String assetPath = 'assets/quran/mushaf_layout.json';

  bool get isEmpty => pages.isEmpty;

  static Future<MushafLayout?> load([AssetBundle? bundle]) async {
    final AssetBundle from = bundle ?? rootBundle;
    String raw;
    try {
      raw = await from.loadString(assetPath);
    } catch (_) {
      return null;
    }
    final Object? decoded = jsonDecode(raw);
    if (decoded is! Map) return null;
    final Object? pages = decoded['pages'];
    if (pages is! List) return null;
    final Map<int, MushafPage> out = <int, MushafPage>{};
    for (final Object? rawPage in pages) {
      if (rawPage is! Map) continue;
      final int number =
          (rawPage['p'] as num?)?.toInt() ?? (rawPage['page'] as num?)?.toInt() ?? 0;
      if (number < 1 || number > 604) continue;
      final Object? rawLines = rawPage['l'] ?? rawPage['lines'];
      if (rawLines is! List) continue;
      final List<MushafLine> lines = <MushafLine>[];
      for (final Object? rawLine in rawLines) {
        final MushafLine? line = MushafLine.fromCompact(rawLine);
        if (line != null) lines.add(line);
      }
      if (lines.isEmpty) continue;
      out[number] = MushafPage(number: number, lines: lines);
    }
    if (out.isEmpty) return null;
    return MushafLayout(
      pages: out,
      source: (decoded['source'] as String? ?? '').trim(),
      licence: (decoded['licence'] as String? ?? '').trim(),
      linesPerPage: (decoded['lines_per_page'] as num?)?.toInt() ?? 15,
    );
  }
}
