import 'package:material_ui/material_ui.dart';

import '../../core/storage.dart';

/// خطة ختمة القرآن: المستخدم بيحدد في كام يوم عايز يختم، والتطبيق بيحسب
/// الورد اليومي ويحفظ اللي اتقرأ.
///
/// الحساب كله من عدد صفحات المصحف (٦٠٤) مش من السور: الورد اليومي لازم
/// يبقى صفحات متساوية عشان يبان في الشاشة «من صفحة كذا لصفحة كذا».
class KhatmaState {
  const KhatmaState._();

  /// صفحات المصحف المدني: ٦٠٤.
  static const int totalPages = 604;

  /// المدد المقترحة، وأقل مدة ممكنة ٧ أيام وأطولها ٦٠٤ يوم.
  static const List<int> presets = <int>[7, 15, 30, 60, 90, 604];

  static final ValueNotifier<int> days = ValueNotifier<int>(30);
  static final ValueNotifier<int> read = ValueNotifier<int>(0);
  static final ValueNotifier<DateTime?> start = ValueNotifier<DateTime?>(null);

  static void load() {
    final int savedDays = AppStorage.getInt(K.khatmaDays, 30);
    days.value = savedDays < 1 || savedDays > totalPages ? 30 : savedDays;
    read.value = AppStorage.getInt(K.khatmaRead).clamp(0, totalPages);
    final String? iso = AppStorage.getString(K.khatmaStart);
    start.value = iso == null ? null : DateTime.tryParse(iso);
  }

  static Future<void> setDays(int value) async {
    final int clamped = value.clamp(1, totalPages);
    days.value = clamped;
    await AppStorage.setInt(K.khatmaDays, clamped);
  }

  static Future<void> setRead(int value) async {
    final int clamped = value.clamp(0, totalPages);
    read.value = clamped;
    await AppStorage.setInt(K.khatmaRead, clamped);
  }

  /// بيبدأ الخطة من النهاردة، وبيصفّر اللي اتقرأ.
  static Future<void> startPlan(DateTime now) async {
    final String iso = DateTime(now.year, now.month, now.day).toIso8601String();
    start.value = DateTime(now.year, now.month, now.day);
    await AppStorage.setString(K.khatmaStart, iso);
    await setRead(0);
  }

  static Future<void> reset() async {
    start.value = null;
    await AppStorage.remove(K.khatmaStart);
    await setRead(0);
  }

  /// الورد اليومي بالصفحات: ٦٠٤ على عدد الأيام، مقرّب لأعلى.
  static int pagesPerDay([int? forDays]) {
    final int d = forDays ?? days.value;
    if (d < 1) return totalPages;
    return (totalPages / d).ceil();
  }

  /// رقم اليوم في الخطة (يبدأ من ١)، أو ٠ لو الخطة ما بدأتش.
  static int dayNumber(DateTime now) {
    final DateTime? from = start.value;
    if (from == null) return 0;
    final DateTime today = DateTime(now.year, now.month, now.day);
    return today.difference(from).inDays + 1;
  }

  /// أول صفحة في ورد النهاردة (تبدأ من ١).
  static int todayFrom([int? readOverride]) {
    final int per = pagesPerDay();
    final int done = readOverride ?? read.value;
    return (done ~/ per) * per + 1;
  }

  /// آخر صفحة في ورد النهاردة.
  static int todayTo([int? readOverride]) {
    final int from = todayFrom(readOverride);
    final int to = from + pagesPerDay() - 1;
    return to > totalPages ? totalPages : to;
  }

  /// نسبة الإنجاز ٠..١.
  static double progress([int? readOverride]) =>
      (readOverride ?? read.value) / totalPages;

  /// التاريخ المتوقع للختم.
  static DateTime? expectedFinish() {
    final DateTime? from = start.value;
    if (from == null) return null;
    return from.add(Duration(days: days.value));
  }
}
