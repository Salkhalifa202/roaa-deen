import 'dart:convert';

import '../../core/storage.dart';

/// علامة على آية: حفظ، ورد، أو تدبّر.
enum AyahMark { memorise, wird, reflect }

extension AyahMarkLabel on AyahMark {
  String get labelAr {
    switch (this) {
      case AyahMark.memorise:
        return 'حفظ';
      case AyahMark.wird:
        return 'ورد';
      case AyahMark.reflect:
        return 'تدبّر';
    }
  }
}

/// ملاحظة المستخدم تحت آية، وعلامتها الملوّنة.
class QuranNote {
  const QuranNote({
    required this.surah,
    required this.ayah,
    required this.text,
    required this.mark,
    required this.at,
  });

  final int surah;
  final int ayah;
  final String text;
  final AyahMark? mark;
  final DateTime at;
}

/// ملاحظات الآيات: كلها في مفتاح واحد، والقراءة بتقرا خريطة كاملة مرة واحدة.
class QuranNotes {
  const QuranNotes._();

  static Map<String, QuranNote> _cache = const <String, QuranNote>{};

  static String keyFor(int surah, int ayah) => '$surah:$ayah';

  static Map<String, QuranNote> get all => _cache;

  static void load() {
    final String? raw = AppStorage.getString(K.quranNotes);
    if (raw == null || raw.isEmpty) {
      _cache = const <String, QuranNote>{};
      return;
    }
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map) {
        _cache = const <String, QuranNote>{};
        return;
      }
      final Map<String, QuranNote> out = <String, QuranNote>{};
      for (final MapEntry<Object?, Object?> e in decoded.entries) {
        final String key = '${e.key}';
        final Object? v = e.value;
        if (v is! Map) continue;
        final List<String> parts = key.split(':');
        if (parts.length != 2) continue;
        final int? surah = int.tryParse(parts[0]);
        final int? ayah = int.tryParse(parts[1]);
        if (surah == null || ayah == null) continue;
        final String? markName = v['m'] as String?;
        out[key] = QuranNote(
          surah: surah,
          ayah: ayah,
          text: (v['t'] as String? ?? '').trim(),
          mark: markName == null
              ? null
              : AyahMark.values.firstWhere(
                  (AyahMark m) => m.name == markName,
                  orElse: () => AyahMark.memorise,
                ),
          at: DateTime.tryParse('${v['at']}') ?? DateTime.now(),
        );
      }
      _cache = out;
    } on FormatException {
      _cache = const <String, QuranNote>{};
    }
  }

  static QuranNote? get(int surah, int ayah) => _cache[keyFor(surah, ayah)];

  static Future<void> save(QuranNote note) async {
    final Map<String, QuranNote> next = <String, QuranNote>{..._cache};
    final String key = keyFor(note.surah, note.ayah);
    if (note.text.isEmpty && note.mark == null) {
      next.remove(key);
    } else {
      next[key] = note;
    }
    _cache = next;
    await _persist();
  }

  static Future<void> _persist() async {
    final Map<String, Object> raw = <String, Object>{
      for (final MapEntry<String, QuranNote> e in _cache.entries)
        e.key: <String, Object?>{
          't': e.value.text,
          'm': e.value.mark?.name,
          'at': e.value.at.toIso8601String(),
        },
    };
    await AppStorage.setString(K.quranNotes, jsonEncode(raw));
  }

  /// ملاحظات مرتبة بالأحدث، لشاشة «ملاحظاتي».
  static List<QuranNote> recent() {
    final List<QuranNote> list = _cache.values.toList()
      ..sort((QuranNote a, QuranNote b) => b.at.compareTo(a.at));
    return list;
  }
}
