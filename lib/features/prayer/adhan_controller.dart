import '../../core/notifications.dart';
import '../../core/settings_controller.dart';
import '../../core/strings.dart';
import 'adhan_sounds.dart';
import 'prayer_service.dart';

/// بيربط إعدادات التنبيه بجدول المواقيت وبيسلّمه للجانب الأصلي.
///
/// الجدول بيتحسب لـ30 يوم قدام، فالتنبيهات بتفضل شغالة لو التطبيق
/// ما اتفتحش أسبوع، وبعد إعادة تشغيل الموبايل الـBootReceiver بيرجع
/// يقرا نفس الجدول من التخزين.
class AdhanController {
  const AdhanController._();

  static const int scheduleDays = 30;

  static Future<void> sync() async {
    final SettingsController settings = SettingsController.instance;
    final PrayerLocation location = PrayerService.savedOrDefault();
    final List<AdhanAlarm> alarms = settings.adhanEnabled
        ? PrayerService.upcomingAlarms(
            location: location,
            methodKey: settings.methodKey,
            hanafi: settings.hanafi,
            prayers: settings.adhanPrayers,
            days: scheduleDays,
          )
        : const <AdhanAlarm>[];

    // صوت كل صلاة بيتبعت لوحده للجانب الأصلي، فالمنبّه بيعرف يشغّل
    // اللي يخصّه وقت ما يضرب، مش صوت واحد لكل الصلوات.
    final Map<String, String> assets = <String, String>{};
    if (settings.adhanSound) {
      for (final String prayer in settings.adhanPrayers) {
        final String asset =
            adhanSoundById(settings.adhanSoundIdFor(prayer)).asset;
        if (asset.isNotEmpty) assets[prayer] = asset;
      }
    }

    await NotificationBridge.syncAdhan(
      enabled: settings.adhanEnabled && alarms.isNotEmpty,
      sound: settings.adhanSound,
      asset: settings.adhanSound
          ? adhanSoundById(settings.adhanSoundId).asset
          : '',
      assets: assets,
      alarms: <Map<String, Object>>[
        for (final AdhanAlarm alarm in alarms) alarm.toMap(),
      ],
    );

    await syncCountdown();
  }

  /// إشعار العدّاد الثابت: بيتحدّث لما المواقيت تتغير بس، والنظام هو اللي
  /// بيحرّك العدّاد نفسه كل ثانية من غير ما يصحّي التطبيق.
  static Future<void> syncCountdown() async {
    final SettingsController settings = SettingsController.instance;
    if (!settings.countdownEnabled) {
      await NotificationBridge.hideCountdown();
      return;
    }
    final NextPrayer next = PrayerService.next(
      location: PrayerService.savedOrDefault(),
      methodKey: settings.methodKey,
      hanafi: settings.hanafi,
    );
    await NotificationBridge.showCountdown(
      title: '${S.nextPrayer}: ${next.slot.name} ${formatClock(next.slot.time)}',
      text: next.isTomorrow ? S.countdownTomorrow : S.countdownText,
      atMillis: next.slot.time.millisecondsSinceEpoch,
    );
  }
}
