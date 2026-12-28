import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// القاعدة: أول اسم يُذكر في أول الكلام لازم يكون اسم البطاقة نفسه أو اسمًا
/// مذكورًا في سطر المجموعة. ده اللي بيمنع بطاقة تلبس شرح اسم تاني.
/// التنوين والتشديد وألف المد بتتشال قبل المقارنة، وإلا الاختبار بيعدّي غلط:
/// «البرّ» في بياناتنا هي «البر» في نص الشيخ.
String _norm(String s) {
  final StringBuffer out = StringBuffer();
  for (final int c in s.runes) {
    if (c >= 0x064B && c <= 0x0652) continue; // تشكيل
    if (c == 0x0670 || c == 0x0640) continue; // ألف خنجرية وتطويل
    int ch = c;
    if (ch == 0x0623 || ch == 0x0625 || ch == 0x0622) ch = 0x0627;
    if (ch == 0x0649) ch = 0x064A;
    if (ch == 0x0629) ch = 0x0647;
    out.writeCharCode(ch);
  }
  return out.toString();
}

bool _isArabicLetter(int c) =>
    (c >= 0x0621 && c <= 0x064A) || c == 0x0671;

int _indexOfWord(String haystack, String needle) {
  int from = 0;
  while (true) {
    final int at = haystack.indexOf(needle, from);
    if (at < 0) return -1;
    final int after = at + needle.length;
    final bool okBefore = at == 0 || !_isArabicLetter(haystack.codeUnitAt(at - 1));
    final bool okAfter = after >= haystack.length || !_isArabicLetter(haystack.codeUnitAt(after));
    if (okBefore && okAfter) return at;
    from = at + 1;
  }
}

String? _firstMentioned(String text, List<String> names, Set<String> exclude) {
  final String head = _norm(text.length > 90 ? text.substring(0, 90) : text);
  String? best;
  int bestAt = 1 << 30;
  for (final String n in names) {
    if (exclude.contains(n)) continue;
    // حدود الكلمة مهمة: «العظيمة» فيها «العظيم»، ومن غير الحدود الاختبار
    // بيفشل على بطاقات سليمة.
    final int at = _indexOfWord(head, _norm(n));
    if (at >= 0 && at < bestAt) {
      bestAt = at;
      best = n;
    }
  }
  return best;
}

void main() {
  test('أول اسم في نص كل بطاقة هو اسمها أو اسم من مجموعتها', () {
    final Map<String, dynamic> root = jsonDecode(
      File('assets/data/asma.json').readAsStringSync(),
    )! as Map<String, dynamic>;
    final List<dynamic> items = root['names']! as List<dynamic>;
    final List<String> names = <String>[
      for (final dynamic i in items) ((i as Map<String, dynamic>)['name'] as String).trim(),
    ];

    final List<String> failures = <String>[];
    for (final dynamic raw in items) {
      final Map<String, dynamic> m = raw as Map<String, dynamic>;
      final String name = (m['name'] as String).trim();
      final String text = ((m['text'] as String?) ?? '').trim();
      if (text.isEmpty) continue;
      final String related = ((m['related'] as String?) ?? '');
      final String? first = _firstMentioned(text, names, <String>{'الله'});
      if (first == null) continue;
      final bool ok = first == name || _norm(related).contains(_norm(first));
      if (!ok) failures.add('$name ← $first');
    }

    expect(failures, isEmpty, reason: 'بطاقات بتحمل شرح اسم تاني: $failures');
  });
}
