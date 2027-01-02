// نظافة الصور المرجعية: كل صورة ليها اختبار بيقراها، ومفيش صورتين
// متطابقة بايت ببايت.
//
// السبب إن ده اختبار: لقينا ٢٨ صورة ميتة وسبع صور بأسماء مختلفة ونفس
// البايتات، والصور المتطابقة دي كانت بتخلي المجموعة تعدّي وهي مش شايفة
// أي فرق — يعني شبكة أمان مخرومة.

import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart' show sha256;
import 'package:flutter_test/flutter_test.dart';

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

    final List<String> orphans = <String>[];
    final Map<String, List<String>> byHash = <String, List<String>>{};
    for (final File f in pngs) {
      final String name = f.uri.pathSegments.last;
      final String stem = name.substring(0, name.length - 4);
      if (!tests.contains(stem)) orphans.add(name);
      final String hash = sha256.convert(f.readAsBytesSync()).toString();
      byHash.putIfAbsent(hash, () => <String>[]).add(name);
    }

    expect(orphans, isEmpty, reason: 'صور مرجعية مفيش اختبار بيقراها: $orphans');

    // استثناءات معروفة، كل واحدة بسبب مكتوب. دي مش "مقبولة": دي أعطال
    // معروفة بتتحاسب لوحدها، والقايمة دي لازم تقصر لحد ما تخلص.
    const List<List<String>> knownDuplicates = <List<String>>[
      // نفس الشاشة متصوّرة مرتين من ملفين مختلفين — واحدة منهم زيادة.
      <String>['home_light.png', 'index_home_light.png'],
      // خطين مختلفين طلعوا نفس الصورة: صفحة الصورة مش بتستخدم pageFontFamily،
      // فالاختبار مش بيختبر الخط أصلًا.
      <String>['mushaf_page_dk1.png', 'mushaf_page_dk2.png'],
      // شيت التفسير فاضي ومليان طلعوا نفس الصورة: المحتوى مش بيترسم.
      <String>['tafsir_sheet.png', 'tafsir_sheet_empty.png'],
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
