import '../../core/notifications.dart';
import '../../core/settings_controller.dart';
import '../../core/strings.dart';
import 'adhan_library.dart';
import 'last_third.dart';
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
        final AdhanSound sound =
            adhanSoundById(settings.adhanSoundIdFor(prayer));
        // الملف المحلي بيتسلّم كـ URI، وتسجيل المكتبة بيتسلّم بمسار الملف
        // المتنزّل؛ والخدمة هي اللي بترجع لنغمة الجهاز لو الملف مش مقروء.
        String asset;
        if (sound.isLocal) {
          asset = settings.adhanLocalUri ?? '';
        } else if (sound.remote) {
          asset = await AdhanLibrary.instance.localPath(sound) ?? '';
        } else {
          asset = sound.asset;
        }
        if (asset.isNotEmpty) assets[prayer] = asset;
      }
    }

    // التنبيه المبكر: منبّه تاني لكل صلاة قبل الأذان بالدقايق المختارة،
    // بقناته وصوته في الجانب الأصلي.
    final List<Map<String, Object>> alarmMaps = <Map<String, Object>>[];

    // منبّه الثلث الأخير: مستقل عن تنبيهات الأذان، وبيتجدول لأقرب ٧ ليالي
    // عشان ياخد مكانه في الجدول قبل ما الحد الأقصى للمنبهات يمتلي.
    if (settings.qiyamAlarmEnabled) {
      final DateTime moment = DateTime.now();
      for (int i = 0; i < 7; i++) {
        final DateTime date =
            DateTime(moment.year, moment.month, moment.day + i);
        final PrayerDay today = PrayerService.dayFor(
          location: location,
          methodKey: settings.methodKey,
          hanafi: settings.hanafi,
          date: date,
        );
        final PrayerDay tomorrow = PrayerService.dayFor(
          location: location,
          methodKey: settings.methodKey,
          hanafi: settings.hanafi,
          date: DateTime(moment.year, moment.month, moment.day + i + 1),
        );
        DateTime? maghrib;
        for (final PrayerSlot slot in today.slots) {
          if (slot.key == 'maghrib') maghrib = slot.time;
        }
        DateTime? fajr;
        for (final PrayerSlot slot in tomorrow.slots) {
          if (slot.key == 'fajr') fajr = slot.time;
        }
        if (maghrib == null || fajr == null) continue;
        final DateTime third = lastThirdStart(
          maghrib: maghrib,
          fajr: fajr,
        );
        if (!third.isAfter(moment)) continue;
        alarmMaps.add(<String, Object>{
          'prayer': 'qiyam',
          'label': S.qiyamLabel,
          'at': third.millisecondsSinceEpoch,
          'kind': 'qiyam',
        });
      }
    }
    for (final AdhanAlarm alarm in alarms) {
      alarmMaps.add(alarm.toMap());
      if (settings.adhanEarlyEnabled) {
        final Map<String, Object> early = alarm.toMap();
        early['at'] = alarm.at
            .subtract(Duration(minutes: settings.adhanEarlyMinutes))
            .millisecondsSinceEpoch;
        early['early'] = true;
        early['minutes'] = settings.adhanEarlyMinutes;
        alarmMaps.add(early);
      }
    }

    await NotificationBridge.syncAdhan(
      enabled: (settings.adhanEnabled && alarms.isNotEmpty) ||
          settings.qiyamAlarmEnabled,
      sound: settings.adhanSound,
      vibrate: settings.adhanVibrate,
      asset: settings.adhanSound
          ? adhanSoundById(settings.adhanSoundId).asset
          : '',
      assets: assets,
      alarms: alarmMaps,
    );

    await syncCountdown();
    await syncWidget();
  }

  /// ودجت الرئيسية: الصلاة القادمة والوقت الباقي، بالأرقام العربية.
  static Future<void> syncWidget() async {
    final SettingsController settings = SettingsController.instance;
    final NextPrayer next = PrayerService.next(
      location: PrayerService.savedOrDefault(),
      methodKey: settings.methodKey,
      hanafi: settings.hanafi,
    );
    await NotificationBridge.updateWidget(
      prayer: '${next.slot.name} · ${formatClock(next.slot.time)}',
      remaining: next.isTomorrow
          ? S.countdownTomorrow
          : formatRemaining(next.remaining),
    );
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
