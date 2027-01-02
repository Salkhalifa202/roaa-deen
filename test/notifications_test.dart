import 'package:deen/core/notifications.dart';
import 'package:deen/core/settings_controller.dart';
import 'package:deen/core/storage.dart';
import 'package:deen/features/prayer/adhan_controller.dart';
import 'package:deen/features/prayer/prayer_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// الجانب الأصلي مش موجود في الاختبارات، فبنستبدل قناة التنبيهات بمستقبل
/// مزيف وبنشوف بالظبط اللي الـDart بيسلّمه: الجدول، الصوت، والعدّاد.
///
/// ده مش اختبار على موبايل حقيقي: اللي بيتأكد هنا هو العقد بين Dart
/// والجانب الأصلي، مش إن الإشعار بيظهر على جهاز.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final List<MethodCall> calls = <MethodCall>[];
  Map<String, Object?> statusResult = <String, Object?>{};

  setUp(() async {
    calls.clear();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
    statusResult = <String, Object?>{
      'supported': true,
      'notifications': true,
      'exactAlarms': true,
      'battery': true,
      'sdk': 34,
    };
    SharedPreferences.setMockInitialValues(<String, Object>{});
    SettingsController.instance.load();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(NotificationBridge.channel,
            (MethodCall call) async {
      calls.add(call);
      if (call.method == 'status') return statusResult;
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(NotificationBridge.channel, null);
  });

  MethodCall lastCall(String method) =>
      calls.lastWhere((MethodCall call) => call.method == method);

  List<MethodCall> callsOf(String method) =>
      calls.where((MethodCall call) => call.method == method).toList();

  test('حالة الإذونات بتترجم من الجانب الأصلي', () async {
    final NotificationStatus status = await NotificationBridge.status();
    expect(status.supported, isTrue);
    expect(status.notifications, isTrue);
    expect(status.exactAlarms, isTrue);
    expect(status.batteryUnrestricted, isTrue);
    expect(status.allClear, isTrue);

    statusResult = <String, Object?>{
      'supported': true,
      'notifications': false,
      'exactAlarms': false,
      'battery': false,
      'sdk': 33,
    };
    final NotificationStatus blocked = await NotificationBridge.status();
    expect(blocked.allClear, isFalse);
    expect(blocked.notifications, isFalse);
  });

  test('تفعيل الأذان بيبعت جدول كامل للجانب الأصلي', () async {
    await SettingsController.instance.setAdhanEnabled(true);
    await AdhanController.sync();

    final MethodCall call = lastCall('syncAdhan');
    final Map<Object?, Object?> args = call.arguments as Map<Object?, Object?>;
    expect(args['enabled'], isTrue);
    expect(args['sound'], isTrue);

    final List<Object?> alarms = args['alarms']! as List<Object?>;
    expect(alarms.length, greaterThan(140));
    final DateTime now = DateTime.now();
    for (final Object? item in alarms) {
      final Map<Object?, Object?> alarm = item! as Map<Object?, Object?>;
      expect(alarm['prayer'], isA<String>());
      expect(alarm['label'], isA<String>());
      final int at = alarm['at']! as int;
      expect(at, greaterThan(now.millisecondsSinceEpoch));
    }
  });

  test('قفل الأذان بيلغي كل المنبهات', () async {
    await SettingsController.instance.setAdhanEnabled(true);
    await AdhanController.sync();
    await SettingsController.instance.setAdhanEnabled(false);
    await AdhanController.sync();

    final Map<Object?, Object?> args =
        lastCall('syncAdhan').arguments as Map<Object?, Object?>;
    expect(args['enabled'], isFalse);
    expect((args['alarms']! as List<Object?>), isEmpty);
  });

  test('اختيار صلاة واحدة بيقلّل الجدول وبيمنع الصلوات التانية', () async {
    await SettingsController.instance.setAdhanEnabled(true);
    for (final String key in <String>['dhuhr', 'asr', 'maghrib', 'isha']) {
      await SettingsController.instance.setAdhanPrayer(key, false);
    }
    await AdhanController.sync();

    final List<Object?> alarms =
        (lastCall('syncAdhan').arguments as Map<Object?, Object?>)['alarms']!
            as List<Object?>;
    expect(alarms, isNotEmpty);
    for (final Object? item in alarms) {
      expect((item! as Map<Object?, Object?>)['prayer'], 'fajr');
    }
  });

  test('التسجيل الافتراضي أذان مضمّن ومساره بيتبعت للجانب الأصلي', () async {
    await SettingsController.instance.setAdhanEnabled(true);
    await AdhanController.sync();

    final Map<Object?, Object?> args =
        lastCall('syncAdhan').arguments as Map<Object?, Object?>;
    expect(args['asset'], 'assets/audio/adhan_qassas.m4a');
  });

  test('نغمة الجهاز بتتبعت كمسار فاضي', () async {
    await SettingsController.instance.setAdhanEnabled(true);
    await SettingsController.instance.setAdhanSoundId('device');
    await AdhanController.sync();

    final Map<Object?, Object?> args =
        lastCall('syncAdhan').arguments as Map<Object?, Object?>;
    expect(args['asset'], '');
  });

  test('المعاينة والإيقاف بيوصلوا للجانب الأصلي', () async {
    await NotificationBridge.previewSound('assets/audio/test.mp3');
    expect(lastCall('previewSound').arguments,
        <String, Object?>{'asset': 'assets/audio/test.mp3'});
    await NotificationBridge.stopSound();
    expect(callsOf('stopSound'), isNotEmpty);
  });

  test('قفل الصوت بيتنقل للجانب الأصلي', () async {
    await SettingsController.instance.setAdhanSound(false);
    await SettingsController.instance.setAdhanEnabled(true);
    await AdhanController.sync();

    final Map<Object?, Object?> args =
        lastCall('syncAdhan').arguments as Map<Object?, Object?>;
    expect(args['sound'], isFalse);
  });

  test('تعديل دقائق المسجد بيدخل في جدول التنبيه', () async {
    await SettingsController.instance.setAdhanEnabled(true);
    await SettingsController.instance.setOffset('maghrib', 7);
    await AdhanController.sync();

    final List<Object?> alarms =
        (lastCall('syncAdhan').arguments as Map<Object?, Object?>)['alarms']!
            as List<Object?>;
    final Map<Object?, Object?> firstMaghrib = alarms
        .cast<Map<Object?, Object?>>()
        .firstWhere((Map<Object?, Object?> alarm) => alarm['prayer'] == 'maghrib');
    final DateTime at =
        DateTime.fromMillisecondsSinceEpoch(firstMaghrib['at']! as int);
    final PrayerDay day = PrayerService.dayFor(
      location: PrayerService.savedOrDefault(),
      methodKey: SettingsController.instance.methodKey,
      hanafi: SettingsController.instance.hanafi,
      date: at,
    );
    final PrayerSlot slot =
        day.slots.firstWhere((PrayerSlot s) => s.key == 'maghrib');
    expect(slot.time, at);
    expect(slot.offsetMinutes, 7);
  });

  test('العدّاد الثابت بيتفتح بالصلاة القادمة وبيتقفل لما يتقفل', () async {
    await SettingsController.instance.setCountdownEnabled(true);
    await AdhanController.syncCountdown();

    final Map<Object?, Object?> args =
        lastCall('showCountdown').arguments as Map<Object?, Object?>;
    final NextPrayer next = PrayerService.next(
      location: PrayerService.savedOrDefault(),
      methodKey: SettingsController.instance.methodKey,
      hanafi: SettingsController.instance.hanafi,
    );
    expect(args['at'], next.slot.time.millisecondsSinceEpoch);
    expect(args['title'], contains(next.slot.name));

    await SettingsController.instance.setCountdownEnabled(false);
    await AdhanController.syncCountdown();
    expect(callsOf('hideCountdown'), isNotEmpty);
  });

  test('من غير قناة أصلية (منصة تانية) مفيش استثناء', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(NotificationBridge.channel, null);
    final NotificationStatus status = await NotificationBridge.status();
    expect(status.supported, isFalse);
    await AdhanController.sync();
    await NotificationBridge.showCountdown(title: 'x', text: 'y', atMillis: 0);
    await NotificationBridge.hideCountdown();
    await NotificationBridge.requestNotifications();
    await NotificationBridge.openExactAlarmSettings();
    await NotificationBridge.requestBatteryExemption();
    await NotificationBridge.openNotificationSettings();
  });
}
