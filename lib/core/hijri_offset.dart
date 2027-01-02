// تصحيح التاريخ الهجري.
//
// التقويم في التطبيق أم القرى، وأم القرى حساب مش رؤية: في رمضان والعيد
// وعاشوراء بيختلف يوم عن الرؤية المحلية، والقارئ مالوش حيلة يصلّح بيه.
// التصحيح هنا بيحرّك التاريخ الهجري بعدد أيام (‎-٢..+٢) وبيتحفظ، وكل مكان
// بيعرض تاريخ هجري لازم يمشي من هنا — مش من `HijriCalendar.fromDate` مباشرة.
import 'package:hijri/hijri_calendar.dart';
import 'package:material_ui/material_ui.dart';

import 'settings_controller.dart';
import 'storage.dart';

class HijriOffset {
  HijriOffset._();

  static const String key = 'hijri.offset';

  /// أقصى تصحيح: يومين في أي اتجاه. أكتر من كده مش اختلاف رؤية، ده غلط.
  static const int maxDays = 2;

  static final ValueNotifier<int> days = ValueNotifier<int>(0);

  static int get value => days.value;

  /// بيتنادى مرة عند الإقلاع.
  static Future<void> load() async {
    final int saved = AppStorage.getInt(key, 0);
    days.value = saved.clamp(-maxDays, maxDays);
  }

  static Future<void> set(int value) async {
    final int clamped = value.clamp(-maxDays, maxDays);
    days.value = clamped;
    await AppStorage.setInt(key, clamped);
    // الشاشات اللي بتعرض التاريخ بتسمع لإعدادات التطبيق: من غير التنبيه ده
    // التاريخ بيفضل قديم لحد ما الشاشة تتبني من جديد.
    SettingsController.instance.notifyListeners();
  }

  /// التاريخ الهجري بعد التصحيح.
  static HijriCalendar fromDate(DateTime date) =>
      HijriCalendar.fromDate(date.add(Duration(days: days.value)));

  /// نص قصير للعرض: «+١» أو «بدون تصحيح».
  static String get label {
    final int v = days.value;
    if (v == 0) return 'بدون تصحيح';
    return v > 0 ? '+${_arabic(v)}' : '-${_arabic(-v)}';
  }

  static String _arabic(int n) => n
      .toString()
      .split('')
      .map((String d) => const <String>['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'][int.parse(d)])
      .join();
}
