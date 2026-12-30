import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../../core/storage.dart';

/// بيانات سورة من الفهرس (مشتقة من quran-data.xml، مش نص قرآني).
class SurahMeta {
  const SurahMeta({
    required this.index,
    required this.name,
    required this.ayas,
    required this.type,
  });

  final int index;
  final String name;
  final int ayas;

  /// Meccan / Medinan كما في ملف المصدر.
  final String type;

  bool get isMeccan => type == 'Meccan';
}

class Ayah {
  const Ayah({required this.number, required this.text});

  final int number;
  final String text;
}

class Surah {
  const Surah({required this.meta, required this.ayahs});

  final SurahMeta meta;
  final List<Ayah> ayahs;
}

/// النص القرآني من مشروع تنزيل (Tanzil)، مخزّن كما وصل بالبايت.
///
/// - الملف: assets/quran/uthmani.txt بصيغة sura|aya|text، والأسطر اللي تبدأ بـ#
///   تعليقات (فيها بلوك حقوق النشر).
/// - لا يتم تعديل النص ولا تطبيعه ولا "إصلاحه" في أي مكان في التطبيق.
/// - أي تطبيع للبحث لازم يكون في ملف مشتق منفصل، والنص المخزّن يفضل زي ما هو.
class QuranRepository {
  QuranRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static final QuranRepository instance = QuranRepository();

  final AssetBundle _bundle;

  static const String textAsset = 'assets/quran/uthmani.txt';
  static const String indexAsset = 'assets/quran/surahs.json';
  static const String metaAsset = 'assets/quran/text_meta.json';

  List<SurahMeta>? _metas;
  Map<int, List<Ayah>>? _ayahs;
  String? _bismillah;
  Map<String, dynamic>? _textMeta;

  bool get isLoaded => _ayahs != null;

  List<SurahMeta> get surahs => _metas ?? const <SurahMeta>[];

  Map<String, dynamic> get textMeta => _textMeta ?? const <String, dynamic>{};

  /// البسملة مأخوذة من أول آية في الفاتحة داخل الملف نفسه — مش مكتوبة بيدي.
  String get bismillah => _bismillah ?? '';

  Future<void> load() async {
    if (_ayahs != null) return;
    final indexRaw = await _bundle.loadString(indexAsset);
    final textRaw = await _bundle.loadString(textAsset);
    final metaRaw = await _bundle.loadString(metaAsset);

    final decoded = _decodeJson(indexRaw);
    _metas = <SurahMeta>[
      for (final s in (decoded['suras'] as List))
        SurahMeta(
          index: (s['index'] as num).toInt(),
          name: s['name'] as String,
          ayas: (s['ayas'] as num).toInt(),
          type: s['type'] as String,
        ),
    ];
    _textMeta = _decodeJson(metaRaw);

    final bySurah = <int, List<Ayah>>{};
    for (final line in textRaw.split('\n')) {
      if (line.isEmpty || line.startsWith('#')) continue;
      final first = line.indexOf('|');
      if (first <= 0) continue;
      final second = line.indexOf('|', first + 1);
      if (second <= 0) continue;
      final surahNumber = int.tryParse(line.substring(0, first));
      final ayahNumber = int.tryParse(line.substring(first + 1, second));
      if (surahNumber == null || ayahNumber == null) continue;
      final text = line.substring(second + 1);
      (bySurah[surahNumber] ??= <Ayah>[]).add(
        Ayah(number: ayahNumber, text: text),
      );
    }
    _ayahs = bySurah;
    _bismillah = bySurah[1]?.isNotEmpty == true ? bySurah[1]!.first.text : '';
  }

  Surah? surah(int index) {
    final metas = _metas;
    final ayahs = _ayahs;
    if (metas == null || ayahs == null) return null;
    final meta = metas.firstWhere(
      (m) => m.index == index,
      orElse: () => metas.first,
    );
    return Surah(meta: meta, ayahs: ayahs[index] ?? const <Ayah>[]);
  }

  // ---- علامة القراءة ----

  int? get lastSurah => AppStorage.getInt(K.quranLastSurah) == 0
      ? null
      : AppStorage.getInt(K.quranLastSurah);

  int? get lastAyah => AppStorage.getInt(K.quranLastAyah) == 0
      ? null
      : AppStorage.getInt(K.quranLastAyah);

  Future<void> saveMark({required int surah, required int ayah}) async {
    await AppStorage.setInt(K.quranLastSurah, surah);
    await AppStorage.setInt(K.quranLastAyah, ayah);
  }

  /// يقرأ أصل نصّي من نفس الـbundle (يُستخدم للفهرس المشتق وأرقام الأجزاء).
  Future<String> loadBundleString(String asset) => _bundle.loadString(asset);

  Map<String, dynamic> _decodeJson(String raw) =>
      (jsonDecode(raw) as Map).cast<String, dynamic>();
}
