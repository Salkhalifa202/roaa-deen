import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';

import '../../core/settings_controller.dart';
import '../../core/strings.dart';
import 'prayer_methods.dart';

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
      'خط العرض \u202A${latitude.toStringAsFixed(3)}\u202C · '
      'خط الطول \u202A${longitude.toStringAsFixed(3)}\u202C';
}

class PrayerSlot {
  const PrayerSlot({
    required this.prayer,
    required this.name,
    required this.time,
  });

  final Prayer prayer;
  final String name;
  final DateTime time;
}

class PrayerDay {
  const PrayerDay({required this.slots, required this.sunrise});

  final List<PrayerSlot> slots;
  final DateTime sunrise;
}

class PrayerService {
  const PrayerService._();

  static const List<(Prayer, String)> _names = <(Prayer, String)>[
    (Prayer.fajr, S.fajr),
    (Prayer.dhuhr, S.dhuhr),
    (Prayer.asr, S.asr),
    (Prayer.maghrib, S.maghrib),
    (Prayer.isha, S.isha),
  ];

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
  }) {
    final params = parametersFor(methodKey: methodKey, hanafi: hanafi);
    final coordinates = Coordinates(location.latitude, location.longitude);
    final day = date ?? DateTime.now();
    final times = PrayerTimes(
      coordinates,
      DateComponents(day.year, day.month, day.day),
      params,
    );
    return PrayerDay(
      sunrise: times.sunrise,
      slots: <PrayerSlot>[
        for (final entry in _names)
          PrayerSlot(
            prayer: entry.$1,
            name: entry.$2,
            time: _timeOf(times, entry.$1),
          ),
      ],
    );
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
  return '$hour:$minute $period';
}

/// "ساعتين و15 دقيقة" — أقرب صياغة للوقت المتبقي.
String formatRemaining(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  if (hours == 0) return '$minutes دقيقة';
  if (hours == 1) return 'ساعة $minutes دقيقة';
  if (hours == 2) return 'ساعتين $minutes دقيقة';
  if (hours <= 10) return '$hours ساعات $minutes دقيقة';
  return '$hours ساعة $minutes دقيقة';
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
    '${_weekdays[date.weekday - 1]} ${date.day} ${_months[date.month - 1]}';
