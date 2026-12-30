import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../daily/daily_content.dart';

/// جوامع الدعاء: تبويب قرآني وتبويب نبوي، منفصلين تمامًا — الآيات من مصحف
/// التطبيق نفسه، والأدعية النبوية من الصحيحين فقط.
class DuasContent {
  const DuasContent({
    required this.quran,
    required this.sunnah,
    required this.source,
  });

  final List<DailyVerse> quran;
  final List<DailyHadith> sunnah;
  final String source;

  static const String assetPath = 'assets/data/duas.json';

  static Future<DuasContent> load([AssetBundle? bundle]) async {
    final AssetBundle from = bundle ?? rootBundle;
    final Object? decoded = jsonDecode(await from.loadString(assetPath));
    if (decoded is! Map<String, dynamic>) {
      return const DuasContent(
        quran: <DailyVerse>[],
        sunnah: <DailyHadith>[],
        source: '',
      );
    }
    final List<DailyVerse> quran = <DailyVerse>[];
    final Object? rawQuran = decoded['quran'];
    if (rawQuran is List) {
      for (final Object? item in rawQuran) {
        if (item is! Map) continue;
        quran.add(
          DailyVerse(
            surah: (item['surah'] as num?)?.toInt() ?? 0,
            surahName: (item['surah_name'] as String? ?? '').trim(),
            ayah: (item['ayah'] as num?)?.toInt() ?? 0,
            text: (item['text'] as String? ?? '').trim(),
          ),
        );
      }
    }
    final List<DailyHadith> sunnah = <DailyHadith>[];
    final Object? rawSunnah = decoded['sunnah'];
    if (rawSunnah is List) {
      for (final Object? item in rawSunnah) {
        if (item is! Map) continue;
        sunnah.add(
          DailyHadith(
            matn: (item['matn'] as String? ?? '').trim(),
            collection: (item['collection'] as String? ?? '').trim(),
            edition: (item['edition'] as String? ?? '').trim(),
            volume: (item['volume'] as String? ?? '').trim(),
            page: (item['page'] as String? ?? '').trim(),
            number: (item['number'] as String? ?? '').trim(),
          ),
        );
      }
    }
    return DuasContent(
      quran: quran,
      sunnah: sunnah,
      source: (decoded['source'] as String? ?? '').trim(),
    );
  }
}
