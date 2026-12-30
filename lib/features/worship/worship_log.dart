import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../core/storage.dart';

/// سجل العبادات اليومي: الصلوات الخمس، أذكار الصباح والمساء، والورد القرآني.
///
/// كل يوم بيتحفظ لوحده بمفتاح فيه تاريخه (`worship.2026-12-29`)، فالسجل
/// بيفضل صحيح لو المستخدم فتح التطبيق بعد نص الليل أو غيّر المنطقة الزمنية.
class WorshipLog {
  const WorshipLog._();

  static const List<String> prayers = <String>[
    'fajr',
    'dhuhr',
    'asr',
    'maghrib',
    'isha',
  ];

  static const String morningAdhkar = 'morning';
  static const String eveningAdhkar = 'evening';
  static const String quranWird = 'quran';

  static const List<String> all = <String>[
    ...prayers,
    morningAdhkar,
    eveningAdhkar,
    quranWird,
  ];

  /// اللي اتعمل النهاردة.
  static final ValueNotifier<Set<String>> today = ValueNotifier<Set<String>>(
    <String>{},
  );

  static String keyFor(DateTime day) =>
      'worship.${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  static void load(DateTime now) {
    final String? raw = AppStorage.getString(keyFor(now));
    if (raw == null) {
      today.value = <String>{};
      return;
    }
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is List) {
        today.value = <String>{
          for (final Object? item in decoded)
            if (item is String && all.contains(item)) item,
        };
        return;
      }
    } on FormatException {
      // سجل تالف: بنبدأ من فاضي بدل ما الشاشة تقع.
    }
    today.value = <String>{};
  }

  static Future<void> toggle(String item, DateTime now) async {
    final Set<String> next = <String>{...today.value};
    if (!next.remove(item)) next.add(item);
    today.value = next;
    await AppStorage.setString(keyFor(now), jsonEncode(next.toList()));
  }

  /// عدد اللي اتعمل النهاردة من إجمالي البنود.
  static int doneCount([Set<String>? items]) =>
      (items ?? today.value).where(all.contains).length;

  static int get total => all.length;

  /// تاريخ السجل كله: كل يوم محفوظ وما فيه.
  ///
  /// الأيام بتتقرأ من مفاتيح التخزين نفسها، فما فيش عدّاد موازي يقدر
  /// يختلف عن السجل الأصلي.
  static Map<DateTime, Set<String>> history() {
    final Map<DateTime, Set<String>> out = <DateTime, Set<String>>{};
    for (final String key in AppStorage.keys()) {
      if (!key.startsWith('worship.')) continue;
      final DateTime? day = DateTime.tryParse(key.substring('worship.'.length));
      if (day == null) continue;
      final String? raw = AppStorage.getString(key);
      if (raw == null) continue;
      try {
        final Object? decoded = jsonDecode(raw);
        if (decoded is! List) continue;
        out[DateTime(day.year, day.month, day.day)] = <String>{
          for (final Object? item in decoded)
            if (item is String && all.contains(item)) item,
        };
      } on FormatException {
        continue;
      }
    }
    return out;
  }
}
