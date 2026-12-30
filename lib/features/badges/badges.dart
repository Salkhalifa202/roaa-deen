import '../worship/worship_log.dart';

/// الأوسمة: أوسمة هادئة تُحسب من السجل الموجود، ولا تُخزَّن ولا تُعدّ مرتين.
///
/// ما فيش عدّاد جديد هنا: كل وسم دالة على سجل العبادات اليومي وعلى صفحات
/// الختمة. لو المستخدم مسح يومًا من السجل، الوسم بيرجع مش مكتمل، لأن
/// الحقيقة هي السجل نفسه.
class Badge {
  const Badge({
    required this.id,
    required this.title,
    required this.condition,
    required this.achieved,
    required this.family,
  });

  final String id;
  final String title;

  /// شرط الوسم بالكلام: بيتكتب في الشاشة بدل أي رقم تقدّمي.
  final String condition;

  final bool achieved;

  /// العائلة: سجل العبادات، أو الختمة. بتُستخدم للتجميع في الشاشة.
  final String family;
}

/// نسبة الأيام المتصلة الأطول المنتهية اليوم أو قبل يوم.
///
/// «متصل» = أي يوم فيه عبادة واحدة على الأقل. اليوم اللي ما فيهوش حاجة
/// بيقطع السلسلة.
int longestStreak(Map<DateTime, Set<String>> days) {
  final List<DateTime> filled = <DateTime>[
    for (final MapEntry<DateTime, Set<String>> entry in days.entries)
      if (entry.value.isNotEmpty) entry.key,
  ]..sort();
  int best = 0;
  int run = 0;
  DateTime? previous;
  for (final DateTime day in filled) {
    if (previous != null && day.difference(previous).inDays == 1) {
      run += 1;
    } else {
      run = 1;
    }
    if (run > best) best = run;
    previous = day;
  }
  return best;
}

/// أطول سلسلة لأيام فيها بند معيّن (الفجر مثلًا).
int longestItemStreak(Map<DateTime, Set<String>> days, String item) {
  final List<DateTime> filled = <DateTime>[
    for (final MapEntry<DateTime, Set<String>> entry in days.entries)
      if (entry.value.contains(item)) entry.key,
  ]..sort();
  int best = 0;
  int run = 0;
  DateTime? previous;
  for (final DateTime day in filled) {
    if (previous != null && day.difference(previous).inDays == 1) {
      run += 1;
    } else {
      run = 1;
    }
    if (run > best) best = run;
    previous = day;
  }
  return best;
}

/// أيام فيها البند ده (مش متصلة).
int daysWith(Map<DateTime, Set<String>> days, String item) => days.entries
    .where((MapEntry<DateTime, Set<String>> e) => e.value.contains(item))
    .length;

/// أيام فيها البندين معًا.
int daysWithBoth(Map<DateTime, Set<String>> days, String a, String b) => days
    .entries
    .where(
      (MapEntry<DateTime, Set<String>> e) =>
          e.value.contains(a) && e.value.contains(b),
    )
    .length;

/// أيام مسجّلة بالكامل (الثمانية كلهم).
int completeDays(Map<DateTime, Set<String>> days) => days.values
    .where((Set<String> done) => done.length >= WorshipLog.all.length)
    .length;

/// كل الأوسمة بحالتها الآن.
List<Badge> computeBadges({
  required Map<DateTime, Set<String>> days,
  required int pagesRead,
}) {
  final int streak = longestStreak(days);
  final int complete = completeDays(days);
  final int fajr = daysWith(days, 'fajr');
  final int adhkarBoth = daysWithBoth(days, WorshipLog.morningAdhkar, WorshipLog.eveningAdhkar);
  final int wird = daysWith(days, WorshipLog.quranWird);

  return <Badge>[
    Badge(
      id: 'first_day',
      family: 'worship',
      title: 'أول يوم',
      condition: 'يوم واحد فيه عبادة مسجّلة.',
      achieved: days.values.any((Set<String> done) => done.isNotEmpty),
    ),
    Badge(
      id: 'streak_7',
      family: 'worship',
      title: 'سبعة أيام متصلة',
      condition: 'سبعة أيام متتالية فيها عبادة مسجّلة كل يوم.',
      achieved: streak >= 7,
    ),
    Badge(
      id: 'streak_30',
      family: 'worship',
      title: 'ثلاثون يومًا متصلة',
      condition: 'ثلاثون يومًا متتالية فيها عبادة مسجّلة كل يوم.',
      achieved: streak >= 30,
    ),
    Badge(
      id: 'streak_100',
      family: 'worship',
      title: 'مئة يوم متصلة',
      condition: 'مئة يوم متتالية فيها عبادة مسجّلة كل يوم.',
      achieved: streak >= 100,
    ),
    Badge(
      id: 'full_day',
      family: 'worship',
      title: 'يوم كامل',
      condition: 'يوم فيه الصلوات الخمس وأذكار الصباح والمساء وورد القرآن.',
      achieved: complete >= 1,
    ),
    Badge(
      id: 'full_ten',
      family: 'worship',
      title: 'عشرة أيام كاملة',
      condition: 'عشرة أيام فيها الثمانية كلهم.',
      achieved: complete >= 10,
    ),
    Badge(
      id: 'fajr_10',
      family: 'worship',
      title: 'الفجر عشرة أيام',
      condition: 'عشرة أيام مسجّل فيها الفجر.',
      achieved: fajr >= 10,
    ),
    Badge(
      id: 'adhkar_week',
      family: 'worship',
      title: 'أذكار الصباح والمساء',
      condition: 'سبعة أيام فيها أذكار الصباح والمساء معًا.',
      achieved: adhkarBoth >= 7,
    ),
    Badge(
      id: 'wird_30',
      family: 'worship',
      title: 'ورد القرآن شهرًا',
      condition: 'ثلاثون يومًا فيها ورد القرآن.',
      achieved: wird >= 30,
    ),
    Badge(
      id: 'pages_100',
      family: 'khatma',
      title: 'مئة صفحة',
      condition: 'بلوغ مئة صفحة في الختمة.',
      achieved: pagesRead >= 100,
    ),
    Badge(
      id: 'half_quran',
      family: 'khatma',
      title: 'نصف المصحف',
      condition: 'بلوغ نصف المصحف: ٣٠٢ صفحة.',
      achieved: pagesRead >= 302,
    ),
    Badge(
      id: 'khatma_done',
      family: 'khatma',
      title: 'ختمة كاملة',
      condition: 'إتمام ٦٠٤ صفحات.',
      achieved: pagesRead >= 604,
    ),
  ];
}
