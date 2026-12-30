import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../core/storage.dart';

/// إحصائيات المسبحة: عدد اليوم، والإجمالي، وسلسلة الأيام المتتابعة.
///
/// المصدر الوحيد للحقيقة هو سجل الأيام المحفوظ (`tasbih.history`) بصيغة
/// `yyyy-mm-dd → عدد`، وبيتحسب منه اليوم والسلسلة. الإجمالي بيتحفظ لوحده
/// لأنه عمره ما بيبدأ من الأول لما السجل بيتقصّر.
class TasbihStats {
  const TasbihStats._();

  static const String _kToday = 'tasbih.today';
  static const String _kTodayKey = 'tasbih.todayKey';
  static const String _kTotal = 'tasbih.total';
  static const String _kHistory = 'tasbih.history';
  static const String _kBest = 'tasbih.best';

  /// أطول مدة بنحتفظ بيها في السجل — كفاية للرسم والسلسلة.
  static const int _historyDays = 120;

  static final ValueNotifier<int> today = ValueNotifier<int>(0);
  static final ValueNotifier<int> total = ValueNotifier<int>(0);
  static final ValueNotifier<int> streak = ValueNotifier<int>(0);
  static final ValueNotifier<int> best = ValueNotifier<int>(0);

  static Map<String, int> _history = <String, int>{};
  static bool _loaded = false;

  static Map<String, int> get history => Map<String, int>.unmodifiable(_history);

  /// مفتاح اليوم في السجل: `yyyy-mm-dd` بالتوقيت المحلي.
  static String dayKey(DateTime now) {
    final String y = now.year.toString().padLeft(4, '0');
    final String m = now.month.toString().padLeft(2, '0');
    final String d = now.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// بيقرأ المحفوظ. بيتنادى مرة واحدة من أول شاشة بتفتح.
  static void load(DateTime now) {
    _history = _readHistory();
    final String key = dayKey(now);
    today.value = AppStorage.getString(_kTodayKey) == key
        ? AppStorage.getInt(_kToday)
        : (_history[key] ?? 0);
    total.value = AppStorage.getInt(_kTotal);
    best.value = AppStorage.getInt(_kBest);
    streak.value = _computeStreak(now);
    _loaded = true;
  }

  static void ensureLoaded(DateTime now) {
    if (!_loaded) load(now);
  }

  /// بيسجّل تسبيحة واحدة في يوم [now].
  static Future<void> record(DateTime now) async {
    ensureLoaded(now);
    final String key = dayKey(now);
    if (AppStorage.getString(_kTodayKey) != key) {
      await AppStorage.setString(_kTodayKey, key);
      await AppStorage.setInt(_kToday, _history[key] ?? 0);
      today.value = _history[key] ?? 0;
    }
    final int nextToday = today.value + 1;
    today.value = nextToday;
    await AppStorage.setInt(_kToday, nextToday);

    final int nextTotal = total.value + 1;
    total.value = nextTotal;
    await AppStorage.setInt(_kTotal, nextTotal);

    _history[key] = nextToday;
    _trim(now);
    await AppStorage.setString(_kHistory, jsonEncode(_history));

    final int current = _computeStreak(now);
    streak.value = current;
    if (current > best.value) {
      best.value = current;
      await AppStorage.setInt(_kBest, current);
    }
  }

  /// عدد التسبيح في يوم واحد.
  static int countOn(DateTime day) => _history[dayKey(day)] ?? 0;

  /// آخر [count] يوم منتهية باليوم الحالي (الأقدم الأول) مع عدد كل يوم.
  static List<({DateTime date, int count})> lastDays(DateTime now, int count) {
    final DateTime day = DateTime(now.year, now.month, now.day);
    final List<({DateTime date, int count})> out = <({DateTime date, int count})>[];
    for (int i = count - 1; i >= 0; i--) {
      final DateTime d = day.subtract(Duration(days: i));
      out.add((date: d, count: _history[dayKey(d)] ?? 0));
    }
    return out;
  }

  /// أعلى عدد في يوم واحد.
  static int get bestDay {
    int bestDay = 0;
    for (final int value in _history.values) {
      if (value > bestDay) bestDay = value;
    }
    return bestDay;
  }

  /// عدد الأيام اللي فيها تسبيح.
  static int get activeDays =>
      _history.values.where((int value) => value > 0).length;

  static int _computeStreak(DateTime now) {
    final DateTime day = DateTime(now.year, now.month, now.day);
    DateTime cursor = day;
    // اليوم الحالي لسه ما انتهاش: السلسلة بتتقطع لو امبارح كان فاضي،
    // مش لو النهارده لسه ما سبّحش.
    if ((_history[dayKey(cursor)] ?? 0) == 0) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    int count = 0;
    while ((_history[dayKey(cursor)] ?? 0) > 0) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  static void _trim(DateTime now) {
    if (_history.length <= _historyDays) return;
    final DateTime limit = DateTime(now.year, now.month, now.day)
        .subtract(const Duration(days: _historyDays));
    _history.removeWhere((String key, int value) {
      final DateTime? parsed = DateTime.tryParse(key);
      return parsed != null && parsed.isBefore(limit);
    });
  }

  static Map<String, int> _readHistory() {
    final String? raw = AppStorage.getString(_kHistory);
    if (raw == null || raw.isEmpty) return <String, int>{};
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map) return <String, int>{};
      return <String, int>{
        for (final MapEntry<Object?, Object?> entry in decoded.entries)
          if (entry.key is String && entry.value is num)
            entry.key! as String: (entry.value! as num).toInt(),
      };
    } catch (_) {
      return <String, int>{};
    }
  }
}
