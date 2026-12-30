import 'dart:convert';
import 'dart:io';

import 'package:deen/core/settings_controller.dart';
import 'package:deen/core/storage.dart';
import 'package:deen/data/models.dart';
import 'package:deen/features/prayer/prayer_service.dart';
import 'package:deen/core/arabic_digits.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// اختبارات المرحلة الثالثة: تعديل دقائق المسجد، التاريخ الهجري، جدول
/// تنبيهات الأذان، وسطر المصدر الثابت.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    // تخزين فاضي جديد لكل اختبار: القيم المزيفة الأول، وبعدها init.
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
    SettingsController.instance.load();
  });

  const PrayerLocation cairo = PrayerLocation(
    latitude: 30.0444,
    longitude: 31.2357,
    label: 'القاهرة',
    isFallback: true,
  );

  group('تعديل دقائق المسجد', () {
    test('التعديل الموجب بيأخّر الوقت والسالب بيقدّمه', () {
      final PrayerDay plain = PrayerService.dayFor(
        location: cairo,
        methodKey: 'egyptian',
        hanafi: false,
        date: DateTime(2026, 12, 28),
        offsets: const <String, int>{},
      );
      final PrayerDay shifted = PrayerService.dayFor(
        location: cairo,
        methodKey: 'egyptian',
        hanafi: false,
        date: DateTime(2026, 12, 28),
        offsets: const <String, int>{'maghrib': 4, 'fajr': -3},
      );

      final DateTime plainMaghrib = plain.slots
          .firstWhere((PrayerSlot slot) => slot.key == 'maghrib')
          .time;
      final DateTime shiftedMaghrib = shifted.slots
          .firstWhere((PrayerSlot slot) => slot.key == 'maghrib')
          .time;
      final DateTime plainFajr =
          plain.slots.firstWhere((PrayerSlot slot) => slot.key == 'fajr').time;
      final DateTime shiftedFajr = shifted.slots
          .firstWhere((PrayerSlot slot) => slot.key == 'fajr')
          .time;

      expect(shiftedMaghrib.difference(plainMaghrib), const Duration(minutes: 4));
      expect(shiftedFajr.difference(plainFajr), const Duration(minutes: -3));
      // الوقت الفلكي الأصلي بيفضل محفوظ جانب الوقت المعدّل.
      final PrayerSlot maghrib =
          shifted.slots.firstWhere((PrayerSlot slot) => slot.key == 'maghrib');
      expect(maghrib.baseTime, plainMaghrib);
      expect(maghrib.offsetMinutes, 4);
      expect(maghrib.isAdjusted, isTrue);
    });

    test('الإعداد بيتحفظ وبيترجع من التخزين', () async {
      await SettingsController.instance.setOffset('asr', 6);
      expect(SettingsController.instance.offsetFor('asr'), 6);

      SettingsController.instance.load();
      expect(SettingsController.instance.offsetFor('asr'), 6);

      await SettingsController.instance.setOffset('asr', 0);
      SettingsController.instance.load();
      expect(SettingsController.instance.offsetFor('asr'), 0);
    });

    test('التعديل محدود بـ±30 دقيقة', () async {
      await SettingsController.instance.setOffset('isha', 90);
      expect(SettingsController.instance.offsetFor('isha'), 30);
      await SettingsController.instance.setOffset('isha', -90);
      expect(SettingsController.instance.offsetFor('isha'), -30);
    });

    test('الصلاة القادمة بتتحسب بالوقت المعدّل', () async {
      await SettingsController.instance.setOffset('maghrib', 20);
      final PrayerDay day = PrayerService.dayFor(
        location: cairo,
        methodKey: 'egyptian',
        hanafi: false,
        date: DateTime(2026, 12, 28),
      );
      final PrayerSlot maghrib =
          day.slots.firstWhere((PrayerSlot slot) => slot.key == 'maghrib');
      // قبل الوقت المعدّل بخمس دقايق: المغرب لسه هو الصلاة القادمة.
      final NextPrayer next = PrayerService.next(
        location: cairo,
        methodKey: 'egyptian',
        hanafi: false,
        now: maghrib.time.subtract(const Duration(minutes: 5)),
      );
      expect(next.slot.key, 'maghrib');
      expect(next.slot.time, maghrib.time);
    });
  });

  group('التاريخ الهجري', () {
    // مرجع التحقق: تقويم أم القرى الرسمي (ummulqura.org.sa/ar/annual-reference)
    // لبدايات شهور 1448: 1 محرم = 16 يونيو 2026، 1 رجب = 10 ديسمبر 2026،
    // 1 رمضان = 8 فبراير 2027، 1 شوال = 9 مارس 2027، 1 ذو الحجة = 7 مايو 2027.
    test('بيطابق تقويم أم القرى الرسمي في شهور مختلفة من 1448', () {
      expect(hijriLabel(DateTime(2026, 6, 16)), '${arabicNumber(1)} محرم ${arabicNumber(1448)} هجري');
      expect(hijriLabel(DateTime(2026, 11, 11)), '${arabicNumber(1)} جمادى الآخرة ${arabicNumber(1448)} هجري');
      expect(hijriLabel(DateTime(2026, 12, 10)), '${arabicNumber(1)} رجب ${arabicNumber(1448)} هجري');
      expect(hijriLabel(DateTime(2027, 2, 8)), '${arabicNumber(1)} رمضان ${arabicNumber(1448)} هجري');
      expect(hijriLabel(DateTime(2027, 3, 9)), '${arabicNumber(1)} شوال ${arabicNumber(1448)} هجري');
      expect(hijriLabel(DateTime(2027, 5, 7)), '${arabicNumber(1)} ذو الحجة ${arabicNumber(1448)} هجري');
      expect(hijriLabel(DateTime(2027, 5, 16)), '${arabicNumber(10)} ذو الحجة ${arabicNumber(1448)} هجري');
    });

    test('النهاردة وبعد كام يوم على جهاز المستخدم', () {
      // نفس اليوم اللي الكارت اتصوّر فيه.
      expect(hijriLabel(DateTime(2026, 12, 28)), '${arabicNumber(19)} رجب ${arabicNumber(1448)} هجري');
      expect(hijriLabel(DateTime(2027, 1, 1)), '${arabicNumber(23)} رجب ${arabicNumber(1448)} هجري');
    });

    test('الصيغة عربية وفيها الشهر والسنة الهجرية', () {
      final String label = hijriLabel(DateTime(2026, 12, 28));
      expect(label.endsWith('هجري'), isTrue);
      final List<String> parts = label.split(' ');
      expect(parts.length, 4);
      expect(int.parse(arabicToInt(parts[0])), inInclusiveRange(1, 30));
      expect(hijriMonths, contains(parts[1]));
      expect(int.parse(arabicToInt(parts[2])), inInclusiveRange(1447, 1449));
    });

    test('اليوم بيتغيّر مع تغيّر التاريخ الميلادي', () {
      final String a = hijriLabel(DateTime(2026, 12, 28));
      final String b = hijriLabel(DateTime(2027, 1, 10));
      expect(a, isNot(b));
    });
  });

  group('جدول تنبيهات الأذان', () {
    test('بيغطي 30 يوم لكل صلاة مختارة وبيرتّب بالوقت', () {
      final DateTime now = DateTime(2026, 12, 28, 9, 30);
      final List<AdhanAlarm> alarms = PrayerService.upcomingAlarms(
        location: cairo,
        methodKey: 'egyptian',
        hanafi: false,
        prayers: const <String>{'fajr', 'dhuhr', 'asr', 'maghrib', 'isha'},
        now: now,
      );
      expect(alarms.length, greaterThan(140));
      expect(alarms.length, lessThanOrEqualTo(150));
      for (int i = 0; i < alarms.length; i++) {
        expect(alarms[i].at.isAfter(now), isTrue);
        if (i > 0) {
          expect(alarms[i].at.isAfter(alarms[i - 1].at), isTrue);
        }
      }
    });

    test('الصلوات غير المختارة مش بتتجدول', () {
      final DateTime now = DateTime(2026, 12, 28, 9, 30);
      final List<AdhanAlarm> alarms = PrayerService.upcomingAlarms(
        location: cairo,
        methodKey: 'egyptian',
        hanafi: false,
        prayers: const <String>{'fajr'},
        now: now,
      );
      expect(alarms, isNotEmpty);
      expect(alarms.every((AdhanAlarm a) => a.prayer == 'fajr'), isTrue);
      expect(alarms.length, lessThanOrEqualTo(30));
    });

    test('وقت التنبيه بيطابق الوقت المعدّل للمسجد', () {
      final DateTime now = DateTime(2026, 12, 28, 9, 30);
      final List<AdhanAlarm> alarms = PrayerService.upcomingAlarms(
        location: cairo,
        methodKey: 'egyptian',
        hanafi: false,
        prayers: const <String>{'maghrib'},
        now: now,
        days: 2,
        // التعديل بيتقرا من الإعدادات جوه dayFor.
      );
      final AdhanAlarm first = alarms.first;
      final PrayerDay day = PrayerService.dayFor(
        location: cairo,
        methodKey: 'egyptian',
        hanafi: false,
        date: first.at,
      );
      final PrayerSlot slot =
          day.slots.firstWhere((PrayerSlot s) => s.key == 'maghrib');
      expect(first.at, slot.time);
    });
  });

  group('سطر المصدر', () {
    Dhikr userItem() => Dhikr.fromJson(
          <String, dynamic>{
            'id': 1,
            'text': 'ذكر',
            'count': 1,
            'reference': 'رواه البخاري ومسلم',
          },
          bookName: 'حصن المسلم',
        );

    Dhikr repoItem() => Dhikr.fromJson(
          <String, dynamic>{
            'id': 1000,
            'text': 'ذكر',
            'count': 1,
            'reference': 'البخاري مع الفتح 11/ 113',
            'source': 'repo:asellam/HisnElMuslim',
          },
          bookName: 'حصن المسلم',
        );

    test('عناصر المستخدم بتاخد السطر الثابت مع مرجع الحديث', () {
      expect(userItem().attribution, 'حصن المسلم · رواه البخاري ومسلم');
    });

    test('عناصر المستودع بتفضل على مرجعها بس', () {
      expect(repoItem().attribution, 'البخاري مع الفتح 11/ 113');
      expect(repoItem().fromOpenRepo, isTrue);
    });

    test('ذكر من غير مرجع بياخد اسم الكتاب لوحده', () {
      final Dhikr bare = Dhikr.fromJson(
        <String, dynamic>{'id': 2, 'text': 'ذكر', 'count': 1},
        bookName: 'حصن المسلم',
      );
      expect(bare.attribution, 'حصن المسلم');
    });

    test('الملف الحقيقي: الـ85 والـ222 كلهم عندهم سطر مصدر', () {
      final String raw = File('assets/data/adhkar.json').readAsStringSync();
      final AdhkarBook book =
          AdhkarBook.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      int user = 0;
      int repo = 0;
      for (final DhikrCategory category in book.categories) {
        for (final Dhikr dhikr in category.items) {
          expect(dhikr.attribution, isNotNull);
          if (dhikr.fromOpenRepo) {
            repo++;
            expect(dhikr.attribution, isNot(contains('حصن المسلم')));
            expect(dhikr.attribution, isNot(contains('repo:')));
          } else {
            user++;
            expect(dhikr.attribution, startsWith('حصن المسلم'));
          }
        }
      }
      expect(user, 85);
      expect(repo, 222);
    });
  });
}
