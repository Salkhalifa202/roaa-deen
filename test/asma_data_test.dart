import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// حارس للبيانات نفسها، من غير أي رسم: لو اسم فقد شرحه أو اتضاف اسم جديد
/// من غير شرح، الاختبار بيفشل قبل ما حد يبص على صورة ويظنها صح.
void main() {
  test('كل اسم في asma.json له شرح إلا الأسماء المعروفة بالنقص', () {
    final Object? decoded = jsonDecode(
      File('assets/data/asma.json').readAsStringSync(),
    );
    final Map<String, dynamic> root = decoded! as Map<String, dynamic>;
    final List<dynamic> names = root['names']! as List<dynamic>;

    // الأسماء اللي لسه من غير شرح من كتاب السعدي، والمصدر البديل لسه ما جاش.
    const Set<String> knownMissing = <String>{
      'العدل',
      'المعز',
      'المذل',
      'المغني',
      'المؤخر',
      'الستار',
      'المعطي',
    };

    final List<String> empty = <String>[];
    for (final dynamic item in names) {
      final Map<String, dynamic> m = item as Map<String, dynamic>;
      final String text = ((m['text'] as String?) ?? '').trim();
      if (text.isEmpty) empty.add(((m['name'] as String?) ?? '').trim());
    }

    expect(names.length, 96, reason: 'عدد الأسماء اتغير');
    expect(
      empty.toSet(),
      knownMissing,
      reason: 'الأسماء اللي من غير شرح بقت: $empty',
    );
  });
}
