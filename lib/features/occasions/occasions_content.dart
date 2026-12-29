import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../daily/daily_content.dart';

/// مناسبة واحدة: عنوان التهنئة، وآية من كتاب الله، وحديث من الصحيحين،
/// وملاحظة قصيرة تحت الكارت (زي إن العيد يُثبت بالرؤية).
class Occasion {
  const Occasion({
    required this.id,
    required this.kicker,
    required this.title,
    required this.note,
    required this.verse,
    required this.hadith,
  });

  final String id;

  /// اسم المناسبة، زي «الجمعة».
  final String kicker;

  /// التهنئة نفسها، زي «جمعة مباركة».
  final String title;

  final String note;
  final DailyVerse verse;
  final DailyHadith hadith;
}

/// بطاقات المناسبات من ملف الأصول.
class OccasionsContent {
  const OccasionsContent({required this.occasions, required this.source});

  final List<Occasion> occasions;
  final String source;

  static const String assetPath = 'assets/data/occasions.json';

  static Future<OccasionsContent> load([AssetBundle? bundle]) async {
    final AssetBundle from = bundle ?? rootBundle;
    final Object? decoded = jsonDecode(await from.loadString(assetPath));
    if (decoded is! Map<String, dynamic>) {
      return const OccasionsContent(occasions: <Occasion>[], source: '');
    }
    final List<Occasion> list = <Occasion>[];
    final Object? raw = decoded['occasions'];
    if (raw is List) {
      for (final Object? item in raw) {
        if (item is! Map) continue;
        final Object? verse = item['verse'];
        final Object? hadith = item['hadith'];
        if (verse is! Map || hadith is! Map) continue;
        list.add(
          Occasion(
            id: (item['id'] as String? ?? '').trim(),
            kicker: (item['kicker'] as String? ?? '').trim(),
            title: (item['title'] as String? ?? '').trim(),
            note: (item['note'] as String? ?? '').trim(),
            verse: DailyVerse(
              surah: (verse['surah'] as num?)?.toInt() ?? 0,
              surahName: (verse['surah_name'] as String? ?? '').trim(),
              ayah: (verse['ayah'] as num?)?.toInt() ?? 0,
              text: (verse['text'] as String? ?? '').trim(),
            ),
            hadith: DailyHadith(
              matn: (hadith['matn'] as String? ?? '').trim(),
              collection: (hadith['collection'] as String? ?? '').trim(),
              edition: (hadith['edition'] as String? ?? '').trim(),
              volume: (hadith['volume'] as String? ?? '').trim(),
              page: (hadith['page'] as String? ?? '').trim(),
              number: (hadith['number'] as String? ?? '').trim(),
            ),
          ),
        );
      }
    }
    return OccasionsContent(
      occasions: list,
      source: (decoded['source'] as String? ?? '').trim(),
    );
  }
}
