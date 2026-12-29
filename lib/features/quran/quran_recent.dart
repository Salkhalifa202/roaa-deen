import 'dart:convert';

import '../../core/storage.dart';

/// آخر مواضع القراءة: خمسة مواضع بترتيب الأحدث، مع تاريخ كل واحد.
class QuranPosition {
  const QuranPosition({
    required this.surah,
    required this.ayah,
    required this.at,
  });

  final int surah;
  final int ayah;
  final DateTime at;
}

class QuranRecent {
  const QuranRecent._();

  static const int max = 5;

  static List<QuranPosition> load() {
    final String? raw = AppStorage.getString(K.quranRecent);
    if (raw == null || raw.isEmpty) return const <QuranPosition>[];
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return const <QuranPosition>[];
      final List<QuranPosition> out = <QuranPosition>[];
      for (final Object? item in decoded) {
        if (item is! Map) continue;
        final int? surah = (item['s'] as num?)?.toInt();
        final int? ayah = (item['a'] as num?)?.toInt();
        final String? iso = item['t'] as String?;
        final DateTime? at = iso == null ? null : DateTime.tryParse(iso);
        if (surah == null || surah < 1 || ayah == null || at == null) continue;
        out.add(QuranPosition(surah: surah, ayah: ayah, at: at));
      }
      return out;
    } on FormatException {
      return const <QuranPosition>[];
    }
  }

  /// بيسجل موضع القراءة، وبيمنع تكرار نفس السورة ونفس الآية فوق بعض.
  static Future<void> record({
    required int surah,
    required int ayah,
    required DateTime now,
  }) async {
    final List<QuranPosition> current = <QuranPosition>[
      QuranPosition(surah: surah, ayah: ayah, at: now),
      ...load().where(
        (QuranPosition p) => !(p.surah == surah && p.ayah == ayah),
      ),
    ];
    final List<QuranPosition> trimmed = current.take(max).toList();
    await AppStorage.setString(
      K.quranRecent,
      jsonEncode(<Map<String, Object>>[
        for (final QuranPosition p in trimmed)
          <String, Object>{
            's': p.surah,
            'a': p.ayah,
            't': p.at.toIso8601String(),
          },
      ]),
    );
  }
}
