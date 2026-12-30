import 'package:flutter/services.dart' show MethodChannel;

import 'storage.dart';

/// إبقاء الشاشة صاحية أثناء القراءة أو التمرير التلقائي أو التلاوة.
///
/// بيتنفّذ في الجانب الأصلي بعلامة `FLAG_KEEP_SCREEN_ON` على النافذة، فمش
/// محتاجين أي مكتبة زيادة. لو القناة مش موجودة (اختبارات أو منصة تانية)
/// النداء بيفشل بهدوء ومفيش أثر على الشاشة.
///
/// السبب إن فيه أكتر من حاجة عايزة الشاشة تفضل صاحية (قراءة، تمرير تلقائي،
/// تلاوة). كل واحدة بتاخد «مسكة» باسمها، والشاشة بتفضل صاحية طول ما فيه
/// مسكة واحدة على الأقل — فإيقاف التلاوة ما يطفيش شاشة حد لسه بيقرأ.
class ScreenAwake {
  const ScreenAwake._();

  static const MethodChannel _channel = MethodChannel('roaa/notifications');

  static final Set<String> _holds = <String>{};

  /// هل المستخدم عايز الشاشة تفضل صاحية وهو بيقرأ؟ الافتراضي آه.
  static bool get readingEnabled => AppStorage.getBool(K.keepAwake, true);

  /// مسكة باسم [reason]: الشاشة تفضل صاحية لحد ما تتساب.
  static Future<void> hold(String reason) async {
    final bool was = _holds.isNotEmpty;
    _holds.add(reason);
    if (!was) await _apply(true);
  }

  /// تسييب المسكة بتاعة [reason]. آخر مسكة بتطفي الشاشة عن وضع البقاء.
  static Future<void> release(String reason) async {
    final bool had = _holds.remove(reason);
    if (had && _holds.isEmpty) await _apply(false);
  }

  /// كل المسكات اتسابت — بيستخدم عند الخروج من الشاشة.
  static Future<void> releaseAll() async {
    if (_holds.isEmpty) return;
    _holds.clear();
    await _apply(false);
  }

  /// هل فيه حاجة لسه ماسكة الشاشة؟ (للاختبارات)
  static bool get isHeld => _holds.isNotEmpty;

  /// النداء المباشر للنظام. الأفضل تستخدم [hold] و[release].
  static Future<void> set(bool on) => _apply(on);

  static Future<void> _apply(bool on) async {
    try {
      await _channel.invokeMethod<void>('keepScreenOn', <String, Object?>{
        'on': on,
      });
    } catch (_) {
      // مفيش قناة أصلية: الشاشة هتقفل بسلوك النظام، وده مش خطأ.
    }
  }
}
