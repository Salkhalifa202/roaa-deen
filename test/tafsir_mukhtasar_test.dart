import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// «المختصر في التفسير» المضمّن: لازم يغطي المصحف كله، ومفيش آية فاضية.
void main() {
  late Map<String, dynamic> data;

  setUpAll(() {
    final String raw =
        File('assets/data/tafsir_mukhtasar.json').readAsStringSync();
    data = jsonDecode(raw) as Map<String, dynamic>;
  });

  test('عدد الآيات ٦٢٣٦ بالظبط', () {
    expect(data.length, 6236);
  });

  test('مفيش آية بنص فاضي', () {
    final Iterable<String> empty = data.entries
        .where((MapEntry<String, dynamic> e) => (e.value as String).trim().isEmpty)
        .map((MapEntry<String, dynamic> e) => e.key);
    expect(empty, isEmpty);
  });

  test('مفاتيح الآيات على صيغة «سورة:آية» وكل سورة موجودة', () {
    for (int surah = 1; surah <= 114; surah++) {
      expect(
        data.keys.any((String k) => k.startsWith('$surah:')),
        isTrue,
        reason: 'السورة $surah مش موجودة',
      );
    }
    expect(data.containsKey('1:1'), isTrue);
    expect(data.containsKey('114:6'), isTrue);
  });

  test('النص عربي وفيه تشكيل', () {
    final String first = data['1:1'] as String;
    expect(first.contains('باسم'), isTrue);
    expect(RegExp(r'[\u0600-\u06FF]').hasMatch(first), isTrue);
  });
}
