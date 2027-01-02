// نظافة الصور المرجعية: كل صورة ليها اختبار بيقراها، ومفيش صورتين
// متطابقة بايت ببايت.
//
// السبب إن ده اختبار: لقينا ٢٨ صورة ميتة وسبع صور بأسماء مختلفة ونفس
// البايتات، والصور المتطابقة دي كانت بتخلي المجموعة تعدّي وهي مش شايفة
// أي فرق — يعني شبكة أمان مخرومة.
//
// تصحيح مهم: أول نسخة من الفحص ده كانت بتدوّر على اسم الصورة كجزء من نص
// ملفات الاختبار. أسماء كتير بتتبني في الاختبار نفسه (`dir_${style.id}`،
// `screen_p$page`)، فمفيش نص بيحتوي على `dir_emerald` حرفيًا — والفحص
// اعتبر ٣١ صورة حيّة «يتيمة» واللي مسحها كسر اختبارات شغالة. الفحص دلوقتي
// بيقرا الأنماط نفسها اللي بتبني الأسماء، مش الاسم النهائي.

import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart' show sha256;
import 'package:flutter_test/flutter_test.dart';

/// أنماط أسماء الصور كما بتبنيها الاختبارات: `name: '...'` في `_render`،
/// و`matchesGoldenFile('goldens/xxx.png')` لما يكون الاسم مكتوب حرفيًا.
/// النمط اللي فيه `${...}` بيتحوّل إلى تعبير نمطي، مش نص حرفي.
List<RegExp> _referencePatterns(String source) {
  final List<RegExp> out = <RegExp>[];
  final RegExp nameArg = RegExp(r"name:\s*'([^']*)'");
  final RegExp literalGolden =
      RegExp(r"matchesGoldenFile\('goldens/([^']*)'\)");

  void addPattern(String raw) {
    String stem = raw;
    if (stem.endsWith('.png')) {
      stem = stem.substring(0, stem.length - 4);
    }
    // `matchesGoldenFile('goldens/$name.png')` هو المساعد العام نفسه: نمط
    // بيطابق أي اسم، فلو دخل في القايمة مبقاش في فحص أصلًا.
    if (stem == r'$name') return;
    final StringBuffer buf = StringBuffer('^');
    int i = 0;
    while (i < stem.length) {
      if (stem.startsWith(r'${', i)) {
        final int end = stem.indexOf('}', i);
        if (end < 0) {
          buf.write(RegExp.escape(stem.substring(i)));
          break;
        }
        buf.write(r'.+');
        i = end + 1;
      } else {
        buf.write(RegExp.escape(stem[i]));
        i++;
      }
    }
    buf.write(r'$');
    out.add(RegExp(buf.toString()));
  }

  for (final RegExpMatch m in nameArg.allMatches(source)) {
    addPattern(m.group(1)!);
  }
  for (final RegExpMatch m in literalGolden.allMatches(source)) {
    addPattern(m.group(1)!);
  }
  // مساعدات تانية بتاخد المسار كامل: `_renderCard(tester, ..., 'goldens/x.png')`.
  for (final RegExpMatch m
      in RegExp(r"'goldens/([^'\n]+)'").allMatches(source)) {
    addPattern(m.group(1)!);
  }
  return out;
}

/// بدايات الأسماء اللي بتتبني بالدمج: `'chrome_$visible'`، `'screen_p$page'`.
/// الصورة بتتعتبر مستخدمة لو اسمها بيبدأ ببداية من دول.
Set<String> _interpolationPrefixes(String source) {
  final Set<String> out = <String>{};
  for (final RegExpMatch m
      in RegExp(r"'([a-z0-9_]{3,})\$").allMatches(source)) {
    out.add(m.group(1)!);
  }
  return out;
}

/// الأسماء اللي بتتبني في مكان وبتتبعت في مكان تاني (زي `_renderQibla(..., 'qibla_good')`)
/// بتوصل للمساعد كوسيط موضعي، مش `name:`. عشان كده بناخد كل نص حرفي في
/// ملفات الاختبار كمرشح، مش بس اللي جنبه `name:`.
Set<String> _literalTokens(String source) {
  final Set<String> out = <String>{};
  for (final RegExpMatch m in RegExp(r"'([^'\n]*)'").allMatches(source)) {
    final String v = m.group(1)!;
    if (RegExp(r'^[a-z0-9_]+$').hasMatch(v)) out.add(v);
  }
  return out;
}

void main() {
  test('كل صورة مرجعية مستخدمة في اختبار، ومفيش صورتين متطابقة', () {
    final Directory dir = Directory('test/goldens');
    expect(dir.existsSync(), isTrue, reason: 'مجلد الصور مش موجود');

    final List<File> pngs = dir
        .listSync()
        .whereType<File>()
        .where((File f) => f.path.endsWith('.png'))
        .toList()
      ..sort((File a, File b) => a.path.compareTo(b.path));

    final String tests = Directory('test')
        .listSync()
        .whereType<File>()
        .where((File f) => f.path.endsWith('.dart'))
        .map((File f) => f.readAsStringSync())
        .join('\n');

    final List<RegExp> patterns = _referencePatterns(tests);
    final Set<String> literals = _literalTokens(tests);
    final Set<String> prefixes = _interpolationPrefixes(tests);

    final List<String> orphans = <String>[];
    final Map<String, List<String>> byHash = <String, List<String>>{};
    for (final File f in pngs) {
      final String name = f.uri.pathSegments.last;
      final String stem = name.substring(0, name.length - 4);
      final bool byPrefix =
          prefixes.any((String pre) => stem.startsWith(pre));
      if (!literals.contains(stem) &&
          !byPrefix &&
          !patterns.any((RegExp p) => p.hasMatch(stem))) {
        orphans.add(name);
      }
      final String hash = sha256.convert(f.readAsBytesSync()).toString();
      byHash.putIfAbsent(hash, () => <String>[]).add(name);
    }

    expect(orphans, isEmpty, reason: 'صور مرجعية مفيش اختبار بيقراها: $orphans');

    // استثناءات معروفة، كل واحدة بسبب مكتوب. دي مش "مقبولة": دي أعطال
    // معروفة بتتحاسب لوحدها، والقايمة دي لازم تقصر لحد ما تخلص.
    const List<List<String>> knownDuplicates = <List<String>>[
      // نفس الشاشة متصوّرة مرتين من ملفين مختلفين — واحدة منهم زيادة.
      <String>['home_light.png', 'index_home_light.png'],
      // خطوط مختلفة طلعت نفس الصورة: صفحة الصورة مش بتستخدم pageFontFamily،
      // فالاختبار مش بيختبر الخط أصلًا. بقى معاهم quran_baqarah_light بعد
      // إعادة التوليد — نفس الصفحة بنفس الخط.
      <String>[
        'mushaf_page_dk1.png',
        'mushaf_page_dk2.png',
        'quran_baqarah_light.png',
      ],
      // نفس الصفحة (الناس) متصوّرة من اختبارين: full_s114 وmushaf_page_nas.
      <String>['full_s114.png', 'mushaf_page_nas.png'],
      // (اتصلح في الاختبار، والصورة لسه القديمة لحد إعادة التوليد الجاية)
      // شيت التفسير كان فاضي ومليان بيطلعوا نفس الصورة: الاختبار
      // كان بيحقن نص الميسر تحت مفتاح ١٦ ويسيب الشيت على «المختصر» الافتراضي،
      // فالصورة كانت حالة «مفيش تفسير». اتصلح في الاختبار نفسه. لو رجعت
      // الصورتين متطابقتين تاني، الفحص هيفشل ويقول.
      <String>['tafsir_sheet.png', 'tafsir_sheet_empty.png'],
      // الوضع (MushafStyle) مش بيأثر على الصفحة المرسومة: الإطار والاتجاه
      // بيتغيروا في الكود بس الصورة الناتجة واحدة في الستة.
      // الخامة royalOnyx طلعت نفس صورة الوضع الافتراضي، نهار وليل: يا إما
      // هي الافتراضي أصلًا يا إما اختيار الخامة مش واصل للمسبحة.
      <String>['tasbih3d_dark.png', 'tasbih3d_material_royalOnyx_dark.png'],
      <String>['tasbih3d_light.png', 'tasbih3d_material_royalOnyx_light.png'],
      <String>[
        'chrome_hidden.png',
        'dir_emerald.png',
        'dir_minimal.png',
        'dir_tezhip.png',
        'full_s24.png',
        'mushaf_page_nur.png',
      ],
    ];
    bool isKnown(List<String> names) => knownDuplicates.any((List<String> k) {
          final Set<String> a = names.toSet();
          final Set<String> b = k.toSet();
          return a.length == b.length && a.containsAll(b);
        });

    final List<List<String>> duplicates = byHash.values
        .where((List<String> names) => names.length > 1)
        .where((List<String> names) => !isKnown(names))
        .toList();
    expect(
      duplicates,
      isEmpty,
      reason: 'صور مرجعية متطابقة بايت ببايت: '
          '${duplicates.map((List<String> n) => jsonEncode(n)).join(", ")}',
    );
  });
}
