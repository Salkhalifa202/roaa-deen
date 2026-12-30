import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// كلمات عامية مصرية: القايمة الحاسمة بتفشّل الاختبار.
///
/// كل الكلمات بحدود كلمة عربية، مش substring: «مش» جوه «مشروع» مش عيب.
const List<String> _decisive = <String>[
  'النهاردة',
  'النهارده',
  'بكره',
  'بكرة',
  'امبارح',
  'مش',
  'مفيش',
  'اللي',
  'دلوقتي',
  'بتاع',
  'بتاعة',
  'بتوع',
  'خلي',
  'عشان',
  'كده',
  'حاجة',
  'لسه',
  'عايز',
  'عاوز',
  'أوي',
  'دول',
  'ديه',
  'هدخل',
  'هروح',
  'هعمل',
  'إزاي',
  'حواليك',
  'كام',
];

/// كلمات ليها استخدام فصيح: بتتطبع كتحذير للمراجعة العينية، وما بتفشّلش.
///
/// «فيه» فصحى في «فيه خير»، و«زي» في «زيّ الشيء»، و«بقى» في «بقِيَ في
/// مكانه»، و«كمان» في «كمان الطريق». فالفشل الآلي عليها بيوقف شغل بحق.
const List<String> _grey = <String>[
  'فيه',
  'زي',
  'بقى',
  'يبقى',
  'كمان',
  'برضه',
  'خلاص',
  'ده',
  'دي',
];

void main() {
  test('لا كلمات عامية في نصوص التطبيق الظاهرة', () {
    final RegExp arabic = RegExp(r'[\u0621-\u064A]');
    final RegExp literal = RegExp(r"'((?:\\.|[^'\\])*)'");
    final List<String> offenders = <String>[];
    final List<String> grey = <String>[];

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
          for (final String word in _decisive) {
            if (_hits(text, word)) {
              offenders.add('${entity.path}:${i + 1}  ($word)  $text');
            }
          }
          for (final String word in _grey) {
            if (_hits(text, word)) {
              grey.add('${entity.path}:${i + 1}  ($word)  $text');
            }
          }
        }
      }
    }

    // التحذيرات بتتطبع في اللوج للمراجعة العينية، وما بتوقفش البناء.
    if (grey.isNotEmpty) {
      // ignore: avoid_print
      print('مراجعة عينية مطلوبة (كلمات ليها استخدام فصيح):');
      for (final String line in grey) {
        // ignore: avoid_print
        print('  $line');
      }
    }

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });
}

/// كلمة بحدود عربية: ما تتقريش جوه كلمة أطول.
bool _hits(String text, String word) {
  final RegExp hit = RegExp(
    '(^|[^\\u0621-\\u064A])$word([^\\u0621-\\u064A]|\$)',
  );
  return hit.hasMatch(text);
}
