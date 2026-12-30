import 'dart:convert';

import '../../core/strings.dart';
import 'quran_repository.dart';

/// جزء من الفهرس: رقم الجزء وأول سورة/آية فيه.
class JuzStart {
  const JuzStart({required this.index, required this.surah, required this.ayah});

  final int index;
  final int surah;
  final int ayah;
}

/// نتيجة بحث في النص القرآني.
class QuranHit {
  const QuranHit({
    required this.surah,
    required this.ayah,
    required this.surahName,
    required this.text,
  });

  final int surah;
  final int ayah;
  final String surahName;
  final String text;
}

/// البحث في النص المخزّن كما هو.
///
/// التطبيع هنا **في الذاكرة فقط**، عشان البحث يلاقي «الرحمن» لو المستخدم
/// كتبها من غير تشكيل أو بألف بدون همزة. النص المعروض والملف المخزّن ما
/// بيتغيروش: البحث بيقرأ، مش بيعدّل.
class QuranSearch {
  QuranSearch(this.repository);

  final QuranRepository repository;
  List<QuranHit>? _all;
  List<String>? _normalised;

  Future<List<JuzStart>> juzStarts() async {
    final raw = await repository.loadBundleString('assets/quran/juzs.json');
    final decoded = (jsonDecode(raw) as Map).cast<String, dynamic>();
    return <JuzStart>[
      for (final j in (decoded['juzs'] as List))
        JuzStart(
          index: (j['index'] as num).toInt(),
          surah: (j['surah'] as num).toInt(),
          ayah: (j['ayah'] as num).toInt(),
        ),
    ];
  }

  Future<void> prepare() async {
    if (_all != null) return;
    // الفهرس المشتق بيتحط في الأصول وقت البناء (CI). لو مش موجود، بنبنيه
    // في الذاكرة — نفس النتيجة، من غير ما نلمس النص المخزّن.
    try {
      final raw = await repository.loadBundleString('assets/quran/search_index.json');
      final decoded = (jsonDecode(raw) as Map).cast<String, dynamic>();
      final ayat = decoded['ayat'] as List;
      final hits = <QuranHit>[];
      final norm = <String>[];
      for (final entry in ayat) {
        final e = (entry as Map).cast<String, dynamic>();
        final surah = (e['s'] as num).toInt();
        final ayah = (e['a'] as num).toInt();
        final text = repository.surah(surah)?.ayahs
            .firstWhere((x) => x.number == ayah, orElse: () => const Ayah(number: 0, text: '')).text ?? '';
        hits.add(QuranHit(
          surah: surah,
          ayah: ayah,
          surahName: repository.surahs
              .firstWhere((m) => m.index == surah,
                  orElse: () => repository.surahs.first)
              .name,
          text: text,
        ));
        norm.add(e['n'] as String);
      }
      _all = hits;
      _normalised = norm;
      return;
    } catch (_) {
      // الفهرس المشتق مش موجود — نبني في الذاكرة.
    }
    _build();
  }

  void _build() {
    if (_all != null) return;
    final hits = <QuranHit>[];
    final norm = <String>[];
    for (final meta in repository.surahs) {
      final surah = repository.surah(meta.index);
      if (surah == null) continue;
      for (final ayah in surah.ayahs) {
        hits.add(QuranHit(
          surah: meta.index,
          ayah: ayah.number,
          surahName: meta.name,
          text: ayah.text,
        ));
        norm.add(normalise(ayah.text));
      }
    }
    _all = hits;
    _normalised = norm;
  }

  List<QuranHit> search(String query, {int limit = 50}) {
    final needle = normalise(query);
    if (needle.isEmpty) return const <QuranHit>[];
    _build();
    final hits = <QuranHit>[];
    final norm = _normalised!;
    for (var i = 0; i < norm.length; i++) {
      if (norm[i].contains(needle)) {
        hits.add(_all![i]);
        if (hits.length >= limit) break;
      }
    }
    return hits;
  }

  /// تطبيع للبحث فقط — لا يُستخدم في أي عرض ولا يُكتب على القرص.
  static String normalise(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      // علامات التشكيل والرموز الوقفية
      if ((rune >= 0x0610 && rune <= 0x061A) ||
          (rune >= 0x064B && rune <= 0x065F) ||
          rune == 0x0670 ||
          (rune >= 0x06D6 && rune <= 0x06ED) ||
          (rune >= 0x08D3 && rune <= 0x08FF) ||
          rune == 0x0640) {
        continue;
      }
      var char = String.fromCharCode(rune);
      if (char == 'أ' || char == 'إ' || char == 'آ' || char == 'ٱ') {
        char = 'ا';
      } else if (char == 'ى') {
        char = 'ي';
      } else if (char == 'ة') {
        char = 'ه';
      }
      buffer.write(char);
    }
    return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}

/// عنوان نتيجة البحث: «البقرة · آية 255».
String hitLabel(QuranHit hit) => '${hit.surahName} · ${S.ayahWord} ${hit.ayah}';
