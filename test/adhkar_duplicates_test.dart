// كتاب الأذكار: موضوع واحد مرة واحدة.
//
// كان في الملف مجموعتين متوازيتين — مجموعة مختارة ومجموعة بصيغة الكتاب —
// فالقارئ بيلاقي «أذكار الصباح» مرتين بصياغتين وعددين مختلفين، ومش عارف
// يتبع أنهي عدد. الاختبار ده بيمنع رجوع ده.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _plain(String t) {
  final StringBuffer out = StringBuffer();
  for (final int r in t.runes) {
    // التشكيل والتطويل والألف بأشكالها والياء والألف المقصورة والتاء المربوطة
    if (r >= 0x064B && r <= 0x0652) continue;
    if (r == 0x0670 || (r >= 0x06D6 && r <= 0x06ED) || r == 0x0640) continue;
    out.writeCharCode(r);
  }
  return out
      .toString()
      .replaceAll('أ', 'ا')
      .replaceAll('إ', 'ا')
      .replaceAll('آ', 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

void main() {
  late Map<String, dynamic> book;

  setUpAll(() {
    book = jsonDecode(File('assets/data/adhkar.json').readAsStringSync())
        as Map<String, dynamic>;
  });

  test('مفيش موضوع متكرر في الكتاب', () {
    final List<dynamic> cats = book['categories'] as List<dynamic>;
    final List<String> ids = <String>[
      for (final dynamic c in cats) (c as Map)['id'] as String,
    ];
    final List<String> titles = <String>[
      for (final dynamic c in cats) _plain((c as Map)['title'] as String),
    ];
    expect(ids.toSet().length, ids.length, reason: 'معرّفات مكررة');
    expect(titles.toSet().length, titles.length,
        reason: 'مواضيع بنفس الاسم: ${titles.where((String t) => titles.where((String x) => x == t).length > 1).toSet()}');
  });

  test('مفيش ذكر متكرر جوه نفس الموضوع', () {
    // التكرار بين الصباح والمساء مش عيب: نفس الذكر بيتقال في الاتنين.
    // العيب إن يتكرر الذكر الواحد مرتين في نفس القسم.
    final List<String> dup = <String>[];
    for (final dynamic c in book['categories'] as List<dynamic>) {
      final Map cat = c as Map;
      final Set<String> seen = <String>{};
      for (final dynamic i in cat['items'] as List<dynamic>) {
        final String key = _plain((i as Map)['text'] as String);
        if (key.isEmpty) continue;
        if (!seen.add(key)) dup.add('${cat['id']}');
      }
    }
    expect(dup, isEmpty, reason: 'أذكار مكررة جوه الموضوع: $dup');
  });

  test('المواضيع الأساسية موجودة مرة واحدة وبمحتوى كامل', () {
    final List<dynamic> cats = book['categories'] as List<dynamic>;
    const List<String> wanted = <String>[
      'morning',
      'evening',
      'sleep',
      'wakeup',
      'after_prayer',
      'prayer_opening',
      'travel',
      'distress_istikhara_quran',
    ];
    for (final String id in wanted) {
      final List<dynamic> found = <dynamic>[
        for (final dynamic c in cats)
          if ((c as Map)['id'] == id) c,
      ];
      expect(found.length, 1, reason: 'الموضوع $id لازم يظهر مرة واحدة');
      expect((found.first as Map)['items'], isNotEmpty);
    }
    // أذكار الصباح هي المجموعة الأغنى: ٢٢ ذكرًا أصليًا + ما انفرد به الكتاب.
    final Map morning = <Map>[
      for (final dynamic c in cats)
        if ((c as Map)["id"] == "morning") c,
    ].first;
    expect((morning['items'] as List<dynamic>).length, greaterThanOrEqualTo(22));
  });
}
