import 'package:adhan/adhan.dart';
import '../../core/hijri_offset.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hijri/hijri_calendar.dart';

import '../../core/settings_controller.dart';
import '../../core/strings.dart';
import 'prayer_methods.dart';
import '../../core/arabic_digits.dart';

/// موقع حساب المواقيت.
class PrayerLocation {
  const PrayerLocation({
    required this.latitude,
    required this.longitude,
    required this.label,
    required this.isFallback,
  });

  final double latitude;
  final double longitude;
  final String label;
  final bool isFallback;

  /// القاهرة: الموقع الافتراضي لو المستخدم رفض إذن الموقع.
  static const PrayerLocation cairo = PrayerLocation(
    latitude: 30.0444,
    longitude: 31.2357,
    label: 'القاهرة',
    isFallback: true,
  );

  String get coords =>
      'خط العرض ${arabicDigits(latitude.toStringAsFixed(3))} · '
      'خط الطول ${arabicDigits(longitude.toStringAsFixed(3))}';
}

class PrayerSlot {
  const PrayerSlot({
    required this.prayer,
    required this.name,
    required this.time,
    this.key = '',
    this.baseTime,
    this.offsetMinutes = 0,
  });

  final Prayer prayer;
  final String name;

  /// الوقت المعروض والمستخدم في العدّاد والتنبيهات (بعد تعديل المسجد).
  final DateTime time;

  /// مفتاح الصلاة في التخزين: fajr / dhuhr / asr / maghrib / isha.
  final String key;

  /// الوقت المحسوب فلكيًا قبل تعديل المسجد.
  final DateTime? baseTime;

  /// دقائق تعديل المسجد المطبَّقة على الوقت.
  final int offsetMinutes;

  bool get isAdjusted => offsetMinutes != 0;
}

class PrayerDay {
  const PrayerDay({required this.slots, required this.sunrise});

  final List<PrayerSlot> slots;
  final DateTime sunrise;
}

class PrayerService {
  const PrayerService._();

  static const List<(String, Prayer, String)> _names =
      <(String, Prayer, String)>[
    ('fajr', Prayer.fajr, S.fajr),
    ('dhuhr', Prayer.dhuhr, S.dhuhr),
    ('asr', Prayer.asr, S.asr),
    ('maghrib', Prayer.maghrib, S.maghrib),
    ('isha', Prayer.isha, S.isha),
  ];

  /// اسم الصلاة بالعربي من مفتاحها.
  static String nameOf(String key) {
    for (final entry in _names) {
      if (entry.$1 == key) return entry.$3;
    }
    return key;
  }

  /// قراءة الموقع الحالي من الـ GPS، مع رجوع للقاهرة لو الإذن مرفوض.
  /// بترجع رسالة توضيحية في [locationDenied] عند الفشل.
  static Future<PrayerLocation> locate() async {
    final settings = SettingsController.instance;
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return _fallback(settings);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return _fallback(settings);
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 20),
        ),
      );
      final location = PrayerLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        label: 'موقعك الحالي',
        isFallback: false,
      );
      await settings.saveLocation(
        lat: location.latitude,
        lng: location.longitude,
        label: location.label,
        isFallback: false,
      );
      return location;
    } catch (_) {
      return _fallback(settings);
    }
  }

  static PrayerLocation _fallback(SettingsController settings) {
    return PrayerLocation(
      latitude: settings.latitude ?? PrayerLocation.cairo.latitude,
      longitude: settings.longitude ?? PrayerLocation.cairo.longitude,
      label: settings.latitude == null ? PrayerLocation.cairo.label : 'آخر موقع محفوظ',
      isFallback: true,
    );
  }

  /// الموقع المحفوظ، أو القاهرة لو مفيش حاجة محفوظة.
  static PrayerLocation savedOrDefault() {
    final settings = SettingsController.instance;
    if (!settings.hasLocation) return PrayerLocation.cairo;
    return PrayerLocation(
      latitude: settings.latitude!,
      longitude: settings.longitude!,
      label: settings.locationLabel ?? PrayerLocation.cairo.label,
      isFallback: settings.locationIsFallback,
    );
  }

  static CalculationParameters parametersFor({
    required String methodKey,
    required bool hanafi,
  }) {
    final params = prayerMethodByKey(methodKey).method.getParameters();
    params.madhab = hanafi ? Madhab.hanafi : Madhab.shafi;
    return params;
  }

  /// مواقيت يوم كامل (فجر…عشاء) بطريقة حساب حقيقية من مكتبة adhan.
  static PrayerDay dayFor({
    required PrayerLocation location,
    required String methodKey,
    required bool hanafi,
    DateTime? date,
    Map<String, int>? offsets,
  }) {
    final params = parametersFor(methodKey: methodKey, hanafi: hanafi);
    final coordinates = Coordinates(location.latitude, location.longitude);
    final day = date ?? DateTime.now();
    final times = PrayerTimes(
      coordinates,
      DateComponents(day.year, day.month, day.day),
      params,
    );
    final Map<String, int> adjust =
        offsets ?? SettingsController.instance.prayerOffsets;
    return PrayerDay(
      sunrise: times.sunrise,
      slots: <PrayerSlot>[
        for (final entry in _names)
          PrayerSlot(
            prayer: entry.$2,
            name: entry.$3,
            key: entry.$1,
            baseTime: _timeOf(times, entry.$2),
            offsetMinutes: adjust[entry.$1] ?? 0,
            time: _timeOf(times, entry.$2)
                .add(Duration(minutes: adjust[entry.$1] ?? 0)),
          ),
      ],
    );
  }

  /// تنبيهات الأذان الجاية لعدد أيام (كل صلاة على حدة)، بترتيب الزمن.
  static List<AdhanAlarm> upcomingAlarms({
    required PrayerLocation location,
    required String methodKey,
    required bool hanafi,
    required Set<String> prayers,
    DateTime? now,
    int days = 30,
  }) {
    final DateTime moment = now ?? DateTime.now();
    final List<AdhanAlarm> alarms = <AdhanAlarm>[];
    for (int i = 0; i < days; i++) {
      final DateTime date = DateTime(
        moment.year,
        moment.month,
        moment.day + i,
      );
      final PrayerDay day = dayFor(
        location: location,
        methodKey: methodKey,
        hanafi: hanafi,
        date: date,
      );
      for (final PrayerSlot slot in day.slots) {
        if (!prayers.contains(slot.key)) continue;
        if (!slot.time.isAfter(moment)) continue;
        alarms.add(AdhanAlarm(prayer: slot.key, label: slot.name, at: slot.time));
      }
    }
    return alarms;
  }

  static DateTime _timeOf(PrayerTimes times, Prayer prayer) {
    switch (prayer) {
      case Prayer.fajr:
        return times.fajr;
      case Prayer.sunrise:
        return times.sunrise;
      case Prayer.dhuhr:
        return times.dhuhr;
      case Prayer.asr:
        return times.asr;
      case Prayer.maghrib:
        return times.maghrib;
      case Prayer.isha:
        return times.isha;
      case Prayer.none:
        return times.fajr;
    }
  }

  /// الصلاة القادمة وكم باقي عليها، مع الانتقال لفجر الغد بعد العشاء.
  static NextPrayer next({
    required PrayerLocation location,
    required String methodKey,
    required bool hanafi,
    DateTime? now,
  }) {
    final moment = now ?? DateTime.now();
    final today = dayFor(
      location: location,
      methodKey: methodKey,
      hanafi: hanafi,
      date: moment,
    );
    for (final slot in today.slots) {
      if (slot.time.isAfter(moment)) {
        return NextPrayer(slot: slot, remaining: slot.time.difference(moment));
      }
    }
    final tomorrow = dayFor(
      location: location,
      methodKey: methodKey,
      hanafi: hanafi,
      date: moment.add(const Duration(days: 1)),
    );
    final fajr = tomorrow.slots.first;
    return NextPrayer(
      slot: fajr,
      remaining: fajr.time.difference(moment),
      isTomorrow: true,
    );
  }
}

/// تنبيه أذان واحد: الصلاة ووقتها (بعد تعديل المسجد).
class AdhanAlarm {
  const AdhanAlarm({
    required this.prayer,
    required this.label,
    required this.at,
  });

  final String prayer;
  final String label;
  final DateTime at;

  Map<String, Object> toMap() => <String, Object>{
        'prayer': prayer,
        'label': label,
        'at': at.millisecondsSinceEpoch,
      };
}

class NextPrayer {
  const NextPrayer({
    required this.slot,
    required this.remaining,
    this.isTomorrow = false,
  });

  final PrayerSlot slot;
  final Duration remaining;
  final bool isTomorrow;
}

/// تنسيق الوقت 12 ساعة بالعربي: "5:12 ص".
String formatClock(DateTime time) {
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');
  final period = time.hour < 12 ? 'ص' : 'م';
  return '${arabicNumber(hour)}:${arabicDigits(minute)} $period';
}

/// "ساعتان و28 دقيقة" — صياغة عربية فصيحة للوقت المتبقي.
///
/// المفرد والمثنى والجمع على القاعدة: ساعة/ساعتان/ساعات/ساعة، وكذلك الدقائق.
String formatRemaining(Duration duration) {
  final int hours = duration.inHours;
  final int minutes = duration.inMinutes.remainder(60);
  if (hours == 0) return _minutesWord(minutes);
  if (minutes == 0) return _hoursWord(hours);
  return '${_hoursWord(hours)} و${_minutesWord(minutes)}';
}

String _hoursWord(int hours) {
  if (hours == 1) return 'ساعة';
  if (hours == 2) return 'ساعتان';
  if (hours <= 10) return '${arabicNumber(hours)} ساعات';
  return '${arabicNumber(hours)} ساعة';
}

String _minutesWord(int minutes) {
  if (minutes == 1) return 'دقيقة';
  if (minutes == 2) return 'دقيقتان';
  if (minutes <= 10) return '${arabicNumber(minutes)} دقائق';
  return '${arabicNumber(minutes)} دقيقة';
}

const List<String> _weekdays = <String>[
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

const List<String> _months = <String>[
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

String formatDateArabic(DateTime date) =>
    '${_weekdays[date.weekday - 1]} ${arabicNumber(date.day)} '
    '${_months[date.month - 1]}';

const List<String> hijriMonths = <String>[
  'محرم',
  'صفر',
  'ربيع الأول',
  'ربيع الآخر',
  'جمادى الأولى',
  'جمادى الآخرة',
  'رجب',
  'شعبان',
  'رمضان',
  'شوال',
  'ذو القعدة',
  'ذو الحجة',
];

/// التاريخ الهجري بتقويم أم القرى: «14 رجب 1448 هجري».
///
/// ده حساب فلكي للتقويم، مش رؤية هلال: بداية الشهر عندنا ممكن تفرق يوم
/// عن إعلان دار الإفتاء، والفرق ده بيظهر في الكارت للناس.
String hijriLabel(DateTime date) {
  final HijriCalendar hijri = HijriOffset.fromDate(date);
  final String month = hijriMonths[(hijri.hMonth - 1).clamp(0, 11)];
  // «هجري» بالكلمة: «هـ» بالتطويل كانت بتتقري زي شرطة جنب السنة في خط
  // الواجهة، والسطر ده فيه أرقام فمينفعش يبقى فيه أي التباس.
  return '${arabicNumber(hijri.hDay)} $month ${arabicNumber(hijri.hYear)} هجري';
}
