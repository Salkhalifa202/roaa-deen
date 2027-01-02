// تصحيح التاريخ الهجري: بيحرّك التاريخ بعدد أيام، بيتحفظ، وبيتظبط على
// ±٢ يوم، وكل عرض للتاريخ بيمشي من نفس الدالة.
import 'package:deen/core/hijri_offset.dart';
import 'package:deen/core/storage.dart';
import 'package:deen/features/prayer/prayer_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
    await HijriOffset.set(0);
  });

  test('بدون تصحيح: نفس أم القرى', () async {
    final DateTime d = DateTime(2027, 3, 20);
    expect(HijriOffset.fromDate(d).hDay, HijriCalendar.fromDate(d).hDay);
    expect(HijriOffset.value, 0);
    expect(HijriOffset.label, 'بدون تصحيح');
  });

  test('+١ يقدّم التاريخ يوم، والملصق بيتغير', () async {
    final DateTime d = DateTime(2027, 3, 20);
    await HijriOffset.set(1);
    final HijriCalendar shifted = HijriCalendar.fromDate(d.add(const Duration(days: 1)));
    expect(HijriOffset.fromDate(d).hDay, shifted.hDay);
    expect(HijriOffset.fromDate(d).hMonth, shifted.hMonth);
    expect(HijriOffset.label, '+١');
  });

  test('التصحيح بيتحفظ وبيتحمّل تاني', () async {
    await HijriOffset.set(-2);
    expect(AppStorage.getInt(HijriOffset.key), -2);
    HijriOffset.days.value = 0; // كأن التطبيق قفل
    await HijriOffset.load();
    expect(HijriOffset.value, -2);
  });

  test('أكتر من يومين بيتظبط على يومين', () async {
    await HijriOffset.set(9);
    expect(HijriOffset.value, HijriOffset.maxDays);
    await HijriOffset.set(-9);
    expect(HijriOffset.value, -HijriOffset.maxDays);
  });

  test('نص التاريخ في التطبيق بيمشي من التصحيح', () async {
    final DateTime d = DateTime(2027, 3, 20);
    await HijriOffset.set(1);
    final String withOffset = hijriLabel(d);
    await HijriOffset.set(0);
    final String without = hijriLabel(d);
    expect(withOffset, isNot(without),
        reason: 'التاريخ المعروض لازم يتغير مع التصحيح');
    expect(withOffset,
        hijriLabel(d.add(const Duration(days: 1))),
        reason: 'التصحيح +١ لازم يساوي تاريخ الغد');
  });
}
