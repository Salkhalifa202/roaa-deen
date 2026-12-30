import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, ByteData, rootBundle;
import 'package:material_ui/material_ui.dart';

/// قاعدة تجويد واحدة: اسم كلاس Quran.com، اسمها العربي، ولونها.
///
/// الألوان مختارة تبان على الخلفية الفاتحة والغامقة، وكل قاعدة ليها لون
/// مختلف عن اللي جنبها زي ما هو متعارف في مصاحف التجويد الملوّنة.
class TajweedRule {
  const TajweedRule({
    required this.id,
    required this.labelAr,
    required this.color,
  });

  final String id;
  final String labelAr;
  final Color color;
}

/// قواعد التجويد لرواية حفص عن عاصم كما تُصنّفها بيانات Quran.com.
///
/// الاسم «قواعد التجويد لرواية حفص عن عاصم» هو عنوان الوضع، والتصنيف نفسه
/// جاي من المصدر مع النص — مش من عندنا.
const List<TajweedRule> tajweedRules = <TajweedRule>[
  TajweedRule(
    id: 'ham_wasl',
    labelAr: 'همزة وصل',
    color: Color(0xFF8D8D8D),
  ),
  TajweedRule(
    id: 'laam_shamsiyah',
    labelAr: 'لام شمسية',
    color: Color(0xFFA6A6A6),
  ),
  TajweedRule(
    id: 'slnt',
    labelAr: 'حرف لا يُنطق',
    color: Color(0xFFBDBDBD),
  ),
  TajweedRule(
    id: 'ghunnah',
    labelAr: 'غنة',
    color: Color(0xFF09B000),
  ),
  TajweedRule(
    id: 'idgham_ghunnah',
    labelAr: 'إدغام بغنة',
    color: Color(0xFF4CAF50),
  ),
  TajweedRule(
    id: 'idgham_wo_ghunnah',
    labelAr: 'إدغام بغير غنة',
    color: Color(0xFF00897B),
  ),
  TajweedRule(
    id: 'idgham_shafawi',
    labelAr: 'إدغام شفوي',
    color: Color(0xFF26A69A),
  ),
  TajweedRule(
    id: 'idgham_mutajanisayn',
    labelAr: 'إدغام متجانسين',
    color: Color(0xFF8D6E63),
  ),
  TajweedRule(
    id: 'idgham_mutaqaribayn',
    labelAr: 'إدغام متقاربين',
    color: Color(0xFFA1887F),
  ),
  TajweedRule(
    id: 'ikhafa',
    labelAr: 'إخفاء',
    color: Color(0xFFD2691E),
  ),
  TajweedRule(
    id: 'ikhafa_shafawi',
    labelAr: 'إخفاء شفوي',
    color: Color(0xFFE57373),
  ),
  TajweedRule(
    id: 'iqlab',
    labelAr: 'إقلاب',
    color: Color(0xFF9C27B0),
  ),
  TajweedRule(
    id: 'qalaqah',
    labelAr: 'قلقلة',
    color: Color(0xFF2CA4AB),
  ),
  TajweedRule(
    id: 'madda_normal',
    labelAr: 'مد طبيعي',
    color: Color(0xFFD5AE2B),
  ),
  TajweedRule(
    id: 'madda_permissible',
    labelAr: 'مد جائز منفصل',
    color: Color(0xFFE4A034),
  ),
  TajweedRule(
    id: 'madda_obligatory',
    labelAr: 'مد واجب متصل',
    color: Color(0xFFF46742),
  ),
  TajweedRule(
    id: 'madda_necessary',
    labelAr: 'مد لازم',
    color: Color(0xFFF40000),
  ),
];

/// ألوان التجويد الستة اللي أعلاه مقيسة من بكسلات الصفحات المطبوعة نفسها
/// (عيّنة ٣ صفحات، ٧٣ ألف بكسل مشبع) ومطابقة لمفتاح QUL/Tarteel لخط V4:
/// مد لازم #F40000، مد واجب متصل #F46742، مد جائز/عارض #E4A034،
/// مد طبيعي #D5AE2B، غنة #09B000، قلقلة #2CA4AB.
/// الباقي (إخفاء/إدغام/إقلاب/تفخيم) لسه بألوان مؤقتة: الصفحة المطبوعة فيها
/// أربع ألوان كمان (#3F48E6، #F53C89، #37BC57، #E70074) مفيش مصدر منشور
/// بيسمّيها، ومش تخمين هنا.

/// القواعد اللي بتظهر في مفتاح الألوان: اللي بتتلفظ فعلًا.
List<TajweedRule> get tajweedLegendRules => <TajweedRule>[
      for (final TajweedRule rule in tajweedRules)
        if (!_silentRules.contains(rule.id)) rule,
    ];

TajweedRule? tajweedRuleById(String id) {
  for (final TajweedRule rule in tajweedRules) {
    if (rule.id == id) return rule;
  }
  return null;
}

/// مقطع من الآية: نص، وقاعدة التجويد اللي بتنطبق عليه (أو لا شيء).
class TajweedRun {
  const TajweedRun({required this.text, this.rule});

  final String text;
  final TajweedRule? rule;
}

final RegExp _tag = RegExp(r'<(/?)([a-zA-Z]+)([^>]*)>');

/// يفكّ وسوم التجويد من النص ويرجّع مقاطع ملوّنة.
///
/// - `<tajweed class=x>` بيفتح قاعدة، و`</tajweed>` بيقفلها.
/// - `<span class=end>` (رقم الآية) بيتشال، لأن التطبيق بيرسم رقم الآية بنفسه.
/// - أي وسم تاني بيتشال من غير ما يأثر على النص.
/// - النص نفسه بيتنقل زي ما هو: مفيش تطبيع ولا تبديل ولا إضافة تشكيل.
List<TajweedRun> parseTajweed(String markup) {
  final List<TajweedRun> runs = <TajweedRun>[];
  final StringBuffer buffer = StringBuffer();
  TajweedRule? current;
  int cursor = 0;
  int skipDepth = 0;

  void flush() {
    if (buffer.isEmpty) return;
    runs.add(TajweedRun(text: buffer.toString(), rule: current));
    buffer.clear();
  }

  for (final RegExpMatch match in _tag.allMatches(markup)) {
    final String plain = markup.substring(cursor, match.start);
    if (plain.isNotEmpty && skipDepth == 0) buffer.write(plain);
    cursor = match.end;

    final bool closing = match.group(1) == '/';
    final String name = (match.group(2) ?? '').toLowerCase();
    final String attrs = match.group(3) ?? '';

    if (name == 'span') {
      // رقم الآية: بنتخطّى اللي جوّاه.
      skipDepth = closing
          ? (skipDepth > 0 ? skipDepth - 1 : 0)
          : skipDepth + 1;
      continue;
    }
    if (name != 'tajweed') continue;

    if (closing) {
      flush();
      current = null;
      continue;
    }
    flush();
    final RegExpMatch? cls = RegExp(r'class=["\s]*([\w_]+)').firstMatch(attrs);
    current = cls == null ? null : tajweedRuleById(cls.group(1)!);
  }
  final String tail = markup.substring(cursor);
  if (tail.isNotEmpty && skipDepth == 0) buffer.write(tail);
  flush();
  return runs;
}

/// كلمة من نص التجويد: نصها كامل، والقاعدة اللي بتتلوّن بيها.
class TajweedWord {
  const TajweedWord({required this.text, this.rule});

  final String text;
  final TajweedRule? rule;
}

/// القواعد اللي معناها «الحرف ما بيتنطقش» — مش بتلوّن الكلمة لوحدها.
const Set<String> _silentRules = <String>{'ham_wasl', 'laam_shamsiyah', 'slnt'};

/// بيقسّم الآية لكلمات، ولكل كلمة قاعدة واحدة.
///
/// السبب إن التلوين على مستوى الكلمة مش الحرف: Flutter بيشكّل كل TextSpan
/// لوحده، فأي قص جوه الكلمة (زي ما الهمزة واللام الشمسية بتتقص) بيكسر
/// اتصال الحروف ويرمي التشكيل بعيد عن موضعه. الكلمة كلها في span واحد
/// بتفضل متصلة ومشكّلة صح زي نص المصحف بالظبط.
///
/// اختيار قاعدة الكلمة: أول قاعدة فيها بتتلفظ (غنة، مد، قلقلة، إخفاء…).
/// الهمزة واللام الشمسية وحروف «slnt» ما بتلوّنش الكلمة، لأن تلوين كلمة
/// كاملة بمعنى «ما بتتنطقش» بيبقى كلام غلط على الكلمة.
List<TajweedWord> tajweedWords(String markup) {
  final List<TajweedRun> runs = parseTajweed(markup);
  final StringBuffer flat = StringBuffer();
  final List<TajweedRule?> perChar = <TajweedRule?>[];
  for (final TajweedRun run in runs) {
    for (final String ch in run.text.split('')) {
      flat.write(ch);
      perChar.add(run.rule);
    }
  }

  final String text = flat.toString();
  final List<TajweedWord> words = <TajweedWord>[];
  int i = 0;
  while (i < text.length) {
    if (text[i].trim().isEmpty) {
      int j = i;
      while (j < text.length && text[j].trim().isEmpty) {
        j++;
      }
      words.add(TajweedWord(text: text.substring(i, j)));
      i = j;
      continue;
    }
    int j = i;
    final List<TajweedRule> seen = <TajweedRule>[];
    while (j < text.length && text[j].trim().isNotEmpty) {
      final TajweedRule? rule = perChar[j];
      if (rule != null && !seen.contains(rule)) seen.add(rule);
      j++;
    }
    TajweedRule? chosen;
    for (final TajweedRule rule in seen) {
      if (!_silentRules.contains(rule.id)) {
        chosen = rule;
        break;
      }
    }
    words.add(TajweedWord(text: text.substring(i, j), rule: chosen));
    i = j;
  }
  return words;
}

/// نص التجويد لكل آية، محمّل مرة واحدة من الأصل.
class TajweedText {
  TajweedText._(this._bySurah, this.source);

  final Map<int, List<String>> _bySurah;
  final String source;

  static const String assetPath = 'assets/quran/tajweed.txt';
  static TajweedText? _instance;

  static Future<TajweedText> load([AssetBundle? bundle]) async {
    if (_instance != null) return _instance!;
    final AssetBundle from = bundle ?? rootBundle;
    final ByteData data = await from.load(assetPath);
    final String raw = utf8.decode(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    final Map<int, List<String>> bySurah = <int, List<String>>{};
    String source = '';
    for (final String line in raw.split('\n')) {
      if (line.isEmpty) continue;
      if (line.startsWith('#')) {
        if (line.contains('api.quran.com')) source = 'api.quran.com';
        continue;
      }
      final int first = line.indexOf('|');
      final int second = line.indexOf('|', first + 1);
      if (first <= 0 || second <= 0) continue;
      final int? surah = int.tryParse(line.substring(0, first));
      final int? ayah = int.tryParse(line.substring(first + 1, second));
      if (surah == null || ayah == null) continue;
      (bySurah[surah] ??= <String>[]).add(line.substring(second + 1));
    }
    _instance = TajweedText._(bySurah, source);
    return _instance!;
  }

  /// نص آية واحدة بوسومه، أو null لو مش موجود.
  String? markup(int surah, int ayah) {
    final List<String>? list = _bySurah[surah];
    if (list == null || ayah < 1 || ayah > list.length) return null;
    return list[ayah - 1];
  }

  int get surahCount => _bySurah.length;

  int get ayahCount =>
      _bySurah.values.fold(0, (int sum, List<String> l) => sum + l.length);

  /// اختبار اتساق: كل سورة عندها نفس عدد آيات الفهرس.
  List<int> mismatchedSurahs(Map<int, int> expectedAyahs) {
    final List<int> bad = <int>[];
    for (final MapEntry<int, int> e in expectedAyahs.entries) {
      final int actual = _bySurah[e.key]?.length ?? 0;
      if (actual != e.value) bad.add(e.key);
    }
    bad.sort();
    return bad;
  }
}

/// ألوان التجويد كما هي في الصفحة المطبوعة — مأخوذة من لوحة CPAL جوه خط
/// الصفحة نفسه (`v4-tajweed`، لوحة ٠)، مش مخترعة عندنا:
/// 000000 نص عادي · A5A5A5 وA3A5A5 رمادي · B50000 · FF7B00 · CE9E00 ·
/// 09B000 · 3F48E6 · 2FADFF · F40000 · 2CA4AB · FF0080 · D8E9D8 ملء الشريط.
///
/// الأسماء اللي جنبها مصدر منشور (QUL/Tarteel، خط V4 نفسه):
/// https://support.tarteel.ai/en/articles/14936922-understanding-tajweed-colors-in-the-tarteel-mushaf
/// والاتنين اللي بلا اسم (تركوازي 2CA4AB، وردي FF0080) الصفحة بتستخدمهم
/// فعلًا ومفيش مصدر بيسمّيهم — سايبينهم بلا اسم بدل التخمين.
class TajweedSwatch {
  const TajweedSwatch({required this.color, this.labelAr, this.source});

  final Color color;

  /// فاضي = اللون مستخدم في الصفحة ومش مسمّى في أي مصدر.
  final String? labelAr;
  final String? source;
}

const List<TajweedSwatch> mushafPageSwatches = <TajweedSwatch>[
  TajweedSwatch(color: Color(0xFFB50000), labelAr: 'مد لازم', source: 'QUL/Tarteel V4'),
  TajweedSwatch(color: Color(0xFFF40000), labelAr: 'مد واجب متصل', source: 'QUL/Tarteel V4'),
  TajweedSwatch(color: Color(0xFFFF7B00), labelAr: 'مد جائز', source: 'QUL/Tarteel V4'),
  TajweedSwatch(color: Color(0xFFCE9E00), labelAr: 'مد طبيعي', source: 'QUL/Tarteel V4'),
  TajweedSwatch(color: Color(0xFF09B000), labelAr: 'غنة', source: 'QUL/Tarteel V4'),
  TajweedSwatch(color: Color(0xFF2FADFF), labelAr: 'قلقلة', source: 'QUL/Tarteel V4'),
  TajweedSwatch(color: Color(0xFF3F48E6), labelAr: 'تفخيم', source: 'QUL/Tarteel V4'),
  TajweedSwatch(color: Color(0xFFA5A5A5), labelAr: 'حرف لا يُنطق', source: 'QUL/Tarteel V4'),
  TajweedSwatch(color: Color(0xFF2CA4AB)),
  TajweedSwatch(color: Color(0xFFFF0080)),
];
