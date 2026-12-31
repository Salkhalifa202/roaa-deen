import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

/// يحوّل الأرقام اللاتينية لأرقام عربية — كل المراجع في التطبيق بالأرقام العربية.
String arabicDigits(int n) {
  const String western = '0123456789';
  const String arabic = '٠١٢٣٤٥٦٧٨٩';
  final StringBuffer out = StringBuffer();
  for (final int c in n.toString().runes) {
    final int i = western.indexOf(String.fromCharCode(c));
    out.write(i >= 0 ? arabic[i] : String.fromCharCode(c));
  }
  return out.toString();
}

/// آية اليوم: السورة ورقم الآية، والنص كما هو في مصحف التطبيق نفسه.
class DailyVerse {
  const DailyVerse({
    required this.surah,
    required this.surahName,
    required this.ayah,
    required this.text,
  });

  final int surah;
  final String surahName;
  final int ayah;
  final String text;

  String get reference => '$surahName · ${arabicDigits(ayah)}';
}

/// حديث اليوم: المتن كما في الطبعة، وموضعه فيها.
///
/// الطبعة جزء من المرجع مش زينة: ترقيم الترمذي يختلف بين شاكر وبشار، وترقيم
/// مسلم اللي على شاملة عدّاد داخلي للموقع مش رقم الطبعة. رقم من غير طبعة
/// ما ينفعش يتحقق منه حد.
class DailyHadith {
  const DailyHadith({
    required this.matn,
    required this.collection,
    this.book = '',
    required this.edition,
    required this.volume,
    required this.page,
    required this.number,
  });

  final String matn;
  final String collection;
  final String book;
  final String edition;
  final String volume;
  final String page;
  final String number;

  String get reference => book.isEmpty
      ? '$collection · حديث $number'
      : '$collection · $book · حديث $number';
}

/// محتوى «آية وحديث اليوم» من ملف الأصول، واختيار اليوم منه.
class DailyContent {
  const DailyContent({
    required this.verses,
    required this.hadiths,
    required this.source,
  });

  final List<DailyVerse> verses;
  final List<DailyHadith> hadiths;
  final String source;

  static const String assetPath = 'assets/data/daily.json';

  static Future<DailyContent> load([AssetBundle? bundle]) async {
    final AssetBundle from = bundle ?? rootBundle;
    final Object? decoded = jsonDecode(await from.loadString(assetPath));
    if (decoded is! Map<String, dynamic>) {
      return const DailyContent(
        verses: <DailyVerse>[],
        hadiths: <DailyHadith>[],
        source: '',
      );
    }
    final List<DailyVerse> verses = <DailyVerse>[];
    final Object? rawVerses = decoded['verses'];
    if (rawVerses is List) {
      for (final Object? item in rawVerses) {
        if (item is! Map) continue;
        verses.add(
          DailyVerse(
            surah: (item['surah'] as num?)?.toInt() ?? 0,
            surahName: (item['surah_name'] as String? ?? '').trim(),
            ayah: (item['ayah'] as num?)?.toInt() ?? 0,
            text: (item['text'] as String? ?? '').trim(),
          ),
        );
      }
    }
    final List<DailyHadith> hadiths = <DailyHadith>[];
    final Object? rawHadiths = decoded['hadiths'];
    if (rawHadiths is List) {
      for (final Object? item in rawHadiths) {
        if (item is! Map) continue;
        hadiths.add(
          DailyHadith(
            matn: (item['matn'] as String? ?? '').trim(),
            collection: (item['collection'] as String? ?? '').trim(),
            book: (item['book'] as String? ?? '').trim(),
            edition: (item['edition'] as String? ?? '').trim(),
            volume: (item['volume'] as String? ?? '').trim(),
            page: (item['page'] as String? ?? '').trim(),
            number: (item['number'] as String? ?? '').trim(),
          ),
        );
      }
    }
    return DailyContent(
      verses: verses,
      hadiths: hadiths,
      source: (decoded['source'] as String? ?? '').trim(),
    );
  }

  /// آية اليوم: نفس الآية لكل الناس في نفس اليوم، وبتتغير مع التاريخ.
  DailyVerse? verseFor(DateTime day) =>
      verses.isEmpty ? null : verses[dayIndex(day, verses.length)];

  DailyHadith? hadithFor(DateTime day) =>
      hadiths.isEmpty ? null : hadiths[dayIndex(day, hadiths.length)];
}

/// رقم اليوم في دورة من `length` عناصر.
///
/// اليوم بالتقويم المحلي (سنة/شهر/يوم) مش بالثانية، عشان الآية ما تتغيرش
/// نص الليل، و`%` في Dart بيرجع سالب فبنطّبه.
int dayIndex(DateTime day, int length) {
  if (length <= 0) return 0;
  final DateTime today = DateTime.utc(day.year, day.month, day.day);
  final int days = today.difference(DateTime.utc(2026, 1, 1)).inDays;
  return ((days % length) + length) % length;
}
