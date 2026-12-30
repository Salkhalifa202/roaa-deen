import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, ByteData, rootBundle;

import 'nawawi_format.dart';

/// مرجع حديث في مجموعة: المجموعة، الرقم، والطبعة اللي الرقم بيتحسب عليها.
class NawawiReference {
  const NawawiReference({
    required this.collection,
    required this.number,
    required this.edition,
  });

  final String collection;
  final String number;
  final String edition;

  /// سطر المرجع كما يظهر على الكارت: «البخاري ١».
  ///
  /// بلا شرطة بين الاسم والرقم: الشرطة محايدة اتجاهيًا، فبتقف بين الرقم
  /// والاسم اللي بعده وبتخلي السطر يتقري بالمقلوب على الشاشة الصغيرة
  /// («البخاري ١٠ — مسلم ١٩٠٧» بدل «البخاري ١ · مسلم ١٩٠٧»).
  String get short =>
      number.isEmpty ? collection : '$collection ${arabicDigits(number)}';
}

/// حديث من الأربعين النووية: المتن مشكولًا كما في الصفحة، وسطر تخريج
/// النووي نفسه، ومراجعه، وشرح ابن رجب منسوبًا له.
class NawawiHadith {
  const NawawiHadith({
    required this.n,
    required this.rawi,
    required this.matn,
    required this.takhrij,
    required this.references,
    required this.inTwoSahihs,
    required this.note,
    required this.sharh,
    required this.sharhSource,
    required this.page,
  });

  final int n;
  final String rawi;
  final String matn;
  final String takhrij;
  final List<NawawiReference> references;

  /// هل الحديث في الصحيحين؟ التلاتاشر اللي بره بيتكتب عليهم إنهم بره.
  final bool inTwoSahihs;

  /// ملاحظة تظهر على الكارت لما التخريج مش محسوم أو اللفظ يخالف المرجع.
  final String note;
  final String sharh;
  final String sharhSource;
  final String page;

  /// سطر المراجع اللي بيتعرض على الكارت.
  String get referenceLine =>
      references.map((NawawiReference r) => r.short).join(' · ');

  /// الطبعة اللي بيتحسب عليها رقم المجموعة، من غير تكرار.
  String get editionLine {
    final Set<String> seen = <String>{};
    final List<String> lines = <String>[];
    for (final NawawiReference r in references) {
      if (r.edition.isEmpty) continue;
      if (seen.add('${r.collection}|${r.edition}')) {
        lines.add('${r.collection}: ${r.edition}');
      }
    }
    return lines.join('\n');
  }
}

/// الأربعين النووية كاملة: ٤٢ حديث، النص من نسخة محققة مضبوطة بالشكل،
/// والتخريج من كلام النووي، والشرح من كلام ابن رجب.
class NawawiContent {
  const NawawiContent({
    required this.hadiths,
    required this.source,
    required this.sharhSource,
  });

  final List<NawawiHadith> hadiths;
  final String source;
  final String sharhSource;

  static const String assetPath = 'assets/data/nawawi.json';

  static const NawawiContent empty = NawawiContent(
    hadiths: <NawawiHadith>[],
    source: '',
    sharhSource: '',
  );

  static Future<NawawiContent> load([AssetBundle? bundle]) async {
    final AssetBundle from = bundle ?? rootBundle;
    // بنقرا البايتات وبنفكّها هنا بدل `loadString`: الملف أكبر من إن
    // `loadString` يخلّص جوه منطقة الاختبار الوهمية، والاختبار كان بيعلّق.
    final ByteData data = await from.load(assetPath);
    final String raw = utf8.decode(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    final Object? decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) return empty;
    final List<NawawiHadith> hadiths = <NawawiHadith>[];
    final Object? rawList = decoded['hadiths'];
    if (rawList is List) {
      for (final Object? item in rawList) {
        if (item is! Map) continue;
        final List<NawawiReference> refs = <NawawiReference>[];
        final Object? rawRefs = item['numbers'];
        if (rawRefs is List) {
          for (final Object? r in rawRefs) {
            if (r is! Map) continue;
            refs.add(
              NawawiReference(
                collection: (r['collection'] as String? ?? '').trim(),
                number: (r['number'] as String? ?? '').trim(),
                edition: (r['edition'] as String? ?? '').trim(),
              ),
            );
          }
        }
        final Map<String, dynamic> sharh =
            (item['sharh'] as Map?)?.cast<String, dynamic>() ??
                <String, dynamic>{};
        hadiths.add(
          NawawiHadith(
            n: (item['n'] as num?)?.toInt() ?? 0,
            rawi: (item['rawi'] as String? ?? '').trim(),
            matn: (item['matn'] as String? ?? '').trim(),
            takhrij: (item['takhrij'] as String? ?? '').trim(),
            references: refs,
            inTwoSahihs: item['in_two_sahihs'] == true,
            note: (item['note'] as String? ?? '').trim(),
            sharh: (sharh['text'] as String? ?? '').trim(),
            sharhSource: (sharh['source'] as String? ?? '').trim(),
            page: (item['page'] as String? ?? '').trim(),
          ),
        );
      }
    }
    hadiths.sort((NawawiHadith a, NawawiHadith b) => a.n.compareTo(b.n));
    final Map<String, dynamic> meta =
        (decoded['meta'] as Map?)?.cast<String, dynamic>() ??
            <String, dynamic>{};
    return NawawiContent(
      hadiths: hadiths,
      source: (meta['source'] as String? ?? '').trim(),
      sharhSource: (meta['sharh_source'] as String? ?? '').trim(),
    );
  }
}
