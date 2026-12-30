import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// فحص نصّي على كود التطبيق: كلمات عامية مصرية ما يصحّ تظهر للمستخدم.
///
/// الفحص ده مش دقيق ١٠٠٪ (بيقرا النصوص بين علامات التنصيص بس، وسايب
/// التعليقات)، فمراجعته بالعين لازمة معاه، لكنه بيمنع رجوع الكلمات
/// اللي اتشالت.
const List<String> _colloquial = <String>[
  'مش',
  'اللي',
  'دلوقتي',
  'بتاع',
  'بتاعة',
  'خلي',
  'عشان',
  'كده',
  'حاجة',
  'لسه',
  'بقى',
  'زي',
  'مفيش',
  'ده',
  'دي',
  'إزاي',
  'عايز',
  'برضه',
  'أكتر',
  'حواليك',
  'كام',
];

void main() {
  test('لا كلمات عامية في نصوص التطبيق الظاهرة', () {
    final RegExp arabic = RegExp(r'[\u0621-\u064A]');
    final RegExp literal = RegExp(r"'((?:\\.|[^'\\])*)'");
    final List<String> offenders = <String>[];
    for (final FileSystemEntity entity
        in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final List<String> lines = entity.readAsLinesSync();
      for (int i = 0; i < lines.length; i++) {
        final int comment = lines[i].indexOf('//');
        final String code =
            comment >= 0 ? lines[i].substring(0, comment) : lines[i];
        for (final RegExpMatch match in literal.allMatches(code)) {
          final String text = match.group(1)!;
          if (!arabic.hasMatch(text)) continue;
          for (final String word in _colloquial) {
            final RegExp hit = RegExp(
              '(^|[^\\u0621-\\u064A])$word([^\\u0621-\\u064A]|\$)',
            );
            if (hit.hasMatch(text)) {
              offenders.add('${entity.path}:${i + 1}  ($word)  $text');
            }
          }
        }
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });
}
