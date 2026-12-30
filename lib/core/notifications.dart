import 'dart:async';

import 'package:flutter/services.dart' show MethodCall, MethodChannel;

/// جسر التنبيهات مع أندرويد.
///
/// كل اللي بيحصل في الخلفية (منبهات دقيقة، قناة الأذان، إشعار العدّاد)
/// مكتوب في الجانب الأصلي، والـDart بيسلّمه الجدول بس. لو القناة مش
/// موجودة (اختبارات، أو منصة تانية) كل دالة بترجع بأمان من غير استثناء.
class NotificationBridge {
  const NotificationBridge._();

  static const MethodChannel channel = MethodChannel('roaa/notifications');

  static final StreamController<Map<String, String>> _adhanOpened =
      StreamController<Map<String, String>>.broadcast();

  /// لما المستخدم يدوس على إشعار الأذان: التطبيق بيفتح شاشة الأذان نفسها.
  static Stream<Map<String, String>> get adhanOpened => _adhanOpened.stream;

  static bool _handlerInstalled = false;

  /// بيتنادى مرة واحدة من التطبيق: بيربط استدعاءات الجانب الأصلي.
  static void installOpenHandler() {
    if (_handlerInstalled) return;
    _handlerInstalled = true;
    channel.setMethodCallHandler((MethodCall call) async {
      if (call.method != 'openAdhan') return null;
      final Map<Object?, Object?>? args = call.arguments as Map<Object?, Object?>?;
      _adhanOpened.add(<String, String>{
        'prayer': args?['prayer']?.toString() ?? '',
        'label': args?['label']?.toString() ?? '',
      });
      return null;
    });
  }

  /// إشعار اتفتح والتطبيق كان مقفول: بنسحب الطلب المحفوظ.
  static Future<Map<String, String>?> takePendingAdhan() async {
    try {
      final Map<Object?, Object?>? result =
          await channel.invokeMethod<Map<Object?, Object?>>('takePendingAdhan');
      if (result == null) return null;
      return <String, String>{
        'prayer': result['prayer']?.toString() ?? '',
        'label': result['label']?.toString() ?? '',
      };
    } catch (_) {
      return null;
    }
  }

  /// حالة الإذونات على الجهاز.
  static Future<NotificationStatus> status() async {
    try {
      final Map<String, Object?>? result =
          await channel.invokeMapMethod<String, Object?>('status');
      if (result == null) return const NotificationStatus();
      return NotificationStatus(
        supported: result['supported'] == true,
        notifications: result['notifications'] == true,
        exactAlarms: result['exactAlarms'] == true,
        batteryUnrestricted: result['battery'] == true,
        sdk: (result['sdk'] as num?)?.toInt() ?? 0,
      );
    } catch (_) {
      return const NotificationStatus();
    }
  }

  /// يسلّم الجدول للجانب الأصلي (أو يلغيه لما التنبيه مقفول).
  /// يحدّث ودجت الرئيسية: اسم الصلاة القادمة والوقت الباقي.
  ///
  /// الودجت بيقرا القيم من التخزين في الجانب الأصلي، فالتطبيق هو المصدر
  /// الوحيد للمواقيت. لو القناة مش موجودة (اختبارات) النداء بيفشل بهدوء.
  static Future<void> updateWidget({
    required String prayer,
    required String remaining,
  }) async {
    try {
      await channel.invokeMethod<void>('updateWidget', <String, Object?>{
        'prayer': prayer,
        'remaining': remaining,
      });
    } catch (_) {
      // مفيش قناة أصلية: مفيش ودجت يتحدّث.
    }
  }

  static Future<void> syncAdhan({
    required bool enabled,
    required bool sound,
    bool vibrate = true,
    required List<Map<String, Object>> alarms,
    String asset = '',
    Map<String, String> assets = const <String, String>{},
  }) async {
    try {
      await channel.invokeMethod<void>('syncAdhan', <String, Object?>{
        'enabled': enabled,
        'sound': sound,
        'vibrate': vibrate,
        'asset': asset,
        'assets': assets,
        'alarms': alarms,
      });
    } catch (_) {
      // منصة مش أندرويد أو قناة مش متاحة — مفيش حاجة تتعمل.
    }
  }

  /// إشعار ثابت فيه عدّاد تنازلي بيتحدّث من النظام نفسه.
  static Future<void> showCountdown({
    required String title,
    required String text,
    required int atMillis,
  }) async {
    try {
      await channel.invokeMethod<void>('showCountdown', <String, Object?>{
        'title': title,
        'text': text,
        'at': atMillis,
      });
    } catch (_) {}
  }

  static Future<void> hideCountdown() async {
    try {
      await channel.invokeMethod<void>('hideCountdown');
    } catch (_) {}
  }

  /// يطلب إذن الإشعارات (أندرويد 13+). بيرجع الحالة بعد الطلب.
  static Future<bool> requestNotifications() async {
    try {
      final bool? granted =
          await channel.invokeMethod<bool>('requestNotifications');
      return granted ?? false;
    } catch (_) {
      return false;
    }
  }

  /// يفتح شاشة «المنبهات والتذكيرات» عشان المستخدم يسمح بالمنبهات الدقيقة.
  static Future<void> openExactAlarmSettings() async {
    try {
      await channel.invokeMethod<void>('openExactAlarmSettings');
    } catch (_) {}
  }

  /// يطلب استثناء تحسين البطارية مع شرح قبلها في الواجهة.
  static Future<void> requestBatteryExemption() async {
    try {
      await channel.invokeMethod<void>('requestBatteryExemption');
    } catch (_) {}
  }

  /// بيعرض مقطع قصير من التسجيل المختار (Service في المقدمة، 20 ثانية).
  static Future<void> previewSound(String asset) async {
    try {
      await channel.invokeMethod<void>('previewSound', <String, Object?>{
        'asset': asset,
      });
    } catch (_) {}
  }

  /// كتم/إرجاع صوت الأذان الشغّال من غير ما الشاشة أو الإشعار يقفلوا.
  static Future<void> muteSound(bool muted) async {
    try {
      await channel.invokeMethod<void>('muteSound', <String, Object?>{
        'muted': muted,
      });
    } catch (_) {}
  }

  /// بيوقف أي معاينة شغالة.
  static Future<void> stopSound() async {
    try {
      await channel.invokeMethod<void>('stopSound');
    } catch (_) {}
  }

  /// بيفتح مستكشف الملفات لاختيار صوت من الجهاز. بيرجع (uri، label) أو null.
  static Future<Map<String, String>?> pickLocalSound() async {
    try {
      final Map<Object?, Object?>? result =
          await channel.invokeMethod<Map<Object?, Object?>>('pickLocalSound');
      if (result == null) return null;
      final String uri = result['uri']?.toString() ?? '';
      final String label = result['label']?.toString() ?? '';
      if (uri.isEmpty) return null;
      return <String, String>{'uri': uri, 'label': label};
    } catch (_) {
      return null;
    }
  }

  /// بيتأكد إن الـ URI المختار لسه مقروء قبل ما نعتمد عليه.
  static Future<bool> checkLocalSound(String uri) async {
    try {
      return await channel.invokeMethod<bool>(
            'checkLocalSound',
            <String, Object?>{'uri': uri},
          ) ??
          false;
    } catch (_) {
      return false;
    }
  }

  /// تذكير المسبحة اليومي: إشعار واحد في الوقت المختار، أو إلغاؤه.
  /// بيتسلّم للجانب الأصلي اللي بيحسب الوقت الجاي ويجدوله.
  static Future<void> syncTasbihReminder({
    required bool enabled,
    int hour = 0,
    int minute = 0,
  }) async {
    try {
      await channel.invokeMethod<void>('syncTasbihReminder', <String, Object?>{
        'enabled': enabled,
        'hour': hour,
        'minute': minute,
      });
    } catch (_) {
      // منصة مش أندرويد أو قناة مش متاحة — مفيش تذكير يتظبط.
    }
  }

  static Future<void> openNotificationSettings() async {
    try {
      await channel.invokeMethod<void>('openNotificationSettings');
    } catch (_) {}
  }
}

/// حالة إذونات التنبيه على الجهاز.
class NotificationStatus {
  const NotificationStatus({
    this.supported = false,
    this.notifications = false,
    this.exactAlarms = false,
    this.batteryUnrestricted = false,
    this.sdk = 0,
  });

  /// هل الجهاز بيدعم قناة التنبيهات (أندرويد 8+).
  final bool supported;

  /// الإشعارات مسموحة للتطبيق.
  final bool notifications;

  /// مسموح بمنبهات دقيقة (أندرويد 12+).
  final bool exactAlarms;

  /// التطبيق مستثنى من تحسين البطارية.
  final bool batteryUnrestricted;

  final int sdk;

  bool get allClear => notifications && exactAlarms && batteryUnrestricted;
}
