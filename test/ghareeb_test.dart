import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// حارس لبيانات غريب القرآن: كل مدخل له كلمة ومعنى، وكل سورة موجودة،
/// والمصدر مكتوب باسمه في الملف نفسه.
void main() {
  late Map<String, dynamic> root;
  late List<dynamic> entries;

  setUpAll(() {
    root = jsonDecode(File('assets/data/ghareeb.json').readAsStringSync())
        as Map<String, dynamic>;
    entries = root['entries']! as List<dynamic>;
  });

  test('المصدر مكتوب باسم الكتاب والمؤلف', () {
    final String source = root['source'] as String;
    expect(source, contains('السراج'));
    expect(source, contains('الخضيري'));
  });

  test('٦٠٩٤ مدخل، كل واحد فيه كلمة ومعنى', () {
    expect(entries.length, 6094);
    int empty = 0;
    for (final dynamic e in entries) {
      final Map<String, dynamic> m = e as Map<String, dynamic>;
      if ((m['w'] as String).trim().isEmpty) empty++;
      if ((m['t'] as String).trim().isEmpty) empty++;
    }
    expect(empty, 0);
  });

  test('كل السور من ١ إلى ١١٤ لها مدخلات', () {
    final Set<int> surahs = <int>{
      for (final dynamic e in entries) (e as Map<String, dynamic>)['s'] as int,
    };
    expect(surahs.length, 114);
    expect(surahs.reduce((int a, int b) => a < b ? a : b), 1);
    expect(surahs.reduce((int a, int b) => a > b ? a : b), 114);
  });

  test('آية الكرسي فيها «القيوم» بمعناها', () {
    final List<Map<String, dynamic>> kursi = <Map<String, dynamic>>[
      for (final dynamic e in entries)
        if ((e as Map<String, dynamic>)['s'] == 2 && e['a'] == 255)
          e,
    ];
    expect(kursi, isNotEmpty);
    expect(kursi.first['w'], contains('الْقَيُّومُ'));
  });
}
