import 'package:flutter/services.dart' show MethodChannel;

/// إبقاء الشاشة صاحية أثناء القراءة أو التمرير التلقائي.
///
/// بيتنفّذ في الجانب الأصلي بعلامة `FLAG_KEEP_SCREEN_ON` على النافذة، فمش
/// محتاجين أي مكتبة زيادة. لو القناة مش موجودة (اختبارات أو منصة تانية)
/// النداء بيفشل بهدوء ومفيش أثر على الشاشة.
class ScreenAwake {
  const ScreenAwake._();

  static const MethodChannel _channel = MethodChannel('roaa/notifications');

  static Future<void> set(bool on) async {
    try {
      await _channel.invokeMethod<void>('keepScreenOn', <String, Object?>{
        'on': on,
      });
    } catch (_) {
      // مفيش قناة أصلية: الشاشة هتقفل بسلوك النظام، وده مش خطأ.
    }
  }
}
