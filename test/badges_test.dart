import 'package:deen/features/badges/badges.dart';
import 'package:deen/features/worship/worship_log.dart';
import 'package:flutter_test/flutter_test.dart';

Map<DateTime, Set<String>> _days(List<List<String>> perDay) {
  final DateTime base = DateTime(2026, 12, 1);
  return <DateTime, Set<String>>{
    for (int i = 0; i < perDay.length; i++)
      base.add(Duration(days: i)): perDay[i].toSet(),
  };
}

void main() {
  test('أطول سلسلة بتقف عند اليوم الفاضي', () {
    final Map<DateTime, Set<String>> days = _days(<List<String>>[
      <String>['fajr'],
      <String>['fajr'],
      <String>[],
      <String>['fajr'],
      <String>['fajr'],
      <String>['fajr'],
    ]);
    expect(longestStreak(days), 3);
  });

  test('السلسلة بتتحسب بالبند نفسه', () {
    final Map<DateTime, Set<String>> days = _days(<List<String>>[
      <String>['fajr'],
      <String>['dhuhr'],
      <String>['fajr'],
      <String>['fajr'],
    ]);
    expect(longestItemStreak(days, 'fajr'), 2);
    expect(daysWith(days, 'fajr'), 3);
    expect(daysWithBoth(days, WorshipLog.morningAdhkar, WorshipLog.eveningAdhkar), 0);
  });

  test('اليوم الكامل لازم الثمانية', () {
    final Map<DateTime, Set<String>> days = _days(<List<String>>[
      WorshipLog.all,
      <String>['fajr', 'dhuhr'],
    ]);
    expect(completeDays(days), 1);
  });

  test('الأوسمة بتتحقق من السجل وصفحات الختمة', () {
    final DateTime base = DateTime(2026, 12, 1);
    final Map<DateTime, Set<String>> days = <DateTime, Set<String>>{
      for (int i = 0; i < 7; i++)
        base.add(Duration(days: i)): WorshipLog.all.toSet(),
    };
    final List<Badge> badges = computeBadges(days: days, pagesRead: 302);
    Map<String, bool> byId = <String, bool>{
      for (final Badge badge in badges) badge.id: badge.achieved,
    };
    expect(byId['first_day'], isTrue);
    expect(byId['streak_7'], isTrue);
    expect(byId['streak_30'], isFalse);
    expect(byId['full_day'], isTrue);
    expect(byId['full_ten'], isFalse);
    expect(byId['fajr_10'], isFalse);
    expect(byId['half_quran'], isTrue);
    expect(byId['khatma_done'], isFalse);
  });

  test('سجل فاضي ما بيدي أي وسم', () {
    final List<Badge> badges = computeBadges(
      days: <DateTime, Set<String>>{},
      pagesRead: 0,
    );
    expect(badges.where((Badge badge) => badge.achieved), isEmpty);
  });
}
