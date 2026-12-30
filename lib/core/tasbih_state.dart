import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../features/tasbih/tasbih_dhikr_library.dart';
import '../features/tasbih/tasbih_my_adhkar.dart';
import '../features/tasbih/tasbih_materials.dart';
import '../features/tasbih/tasbih_stats.dart';
import 'notifications.dart';
import 'storage.dart';

/// حالة المسبحة: العدّاد والهدف والذكر المختار، مشتركة بين الشاشة الرئيسية
/// وشاشة المسبحة، ومحفوظة كلها من مكان واحد (مش من جوه الويدجتس).
class TasbihState {
  const TasbihState._();

  static const String _kDhikr = 'tasbih.dhikr';
  static const String _kSound = 'tasbih.sound';
  static const String _kHaptic = 'tasbih.haptic';
  static const String _kMaterial = 'tasbih.material';
  static const String _kReminder = 'tasbih.reminder';

  static const List<int> targets = <int>[33, 99, 100, 1000];

  static final ValueNotifier<int> count = ValueNotifier<int>(0);
  static final ValueNotifier<int> target = ValueNotifier<int>(33);
  static final ValueNotifier<int> phraseIndex = ValueNotifier<int>(0);
  static final ValueNotifier<int> dhikrIndex = ValueNotifier<int>(0);
  static final ValueNotifier<bool> sound = ValueNotifier<bool>(true);
  static final ValueNotifier<bool> haptic = ValueNotifier<bool>(true);
  static final ValueNotifier<TasbihMaterial> material =
      ValueNotifier<TasbihMaterial>(TasbihMaterial.royalOnyx);

  /// ذكر شخصي من «أذكاري» — بياخد الأولوية على ذكر المكتبة لما يكون مختارًا.
  static final ValueNotifier<TasbihDhikr?> custom = ValueNotifier<TasbihDhikr?>(
    null,
  );

  /// وقت التذكير اليومي «HH:mm»، ونص فاضي معناه متوقف.
  static final ValueNotifier<String> reminder = ValueNotifier<String>('');

  /// الذكر المختار من مكتبة الأذكار.
  static TasbihDhikr get dhikr =>
      custom.value ??
      tasbihLibrary[dhikrIndex.value.clamp(0, tasbihLibrary.length - 1)];

  static void load() {
    count.value = AppStorage.getInt(K.tasbihCount);
    final int savedTarget = AppStorage.getInt(K.tasbihTarget, 33);
    target.value = savedTarget > 0 ? savedTarget : 33;
    phraseIndex.value = AppStorage.getInt(K.tasbihPhrase)
        .clamp(0, AppStorage.getInt('tasbih.phraseCount', 4) - 1);
    final String? savedId = AppStorage.getString(_kDhikr);
    final TasbihDhikr? savedCustom = MyAdhkarStore.byFullId(savedId);
    custom.value = savedCustom;
    final TasbihDhikr savedDhikr = tasbihDhikrById(savedId);
    dhikrIndex.value = tasbihLibrary.indexOf(savedDhikr);
    sound.value = AppStorage.getBool(_kSound, true);
    haptic.value = AppStorage.getBool(_kHaptic, true);
    material.value = tasbihMaterialById(AppStorage.getString(_kMaterial));
    reminder.value = AppStorage.getString(_kReminder) ?? '';
    // التذكير المحفوظ بيتسلّم للجانب الأصلي تاني بعد أي إعادة تشغيل للتطبيق.
    unawaited(_syncReminder(reminder.value));
  }

  static Future<void> setCount(int value) async {
    count.value = value;
    await AppStorage.setInt(K.tasbihCount, value);
  }

  static Future<int> increment() async {
    final int next = count.value + 1;
    await setCount(next);
    // كل تسبيحة بتتحسب في الإحصائيات، من أي شاشة جت.
    await TasbihStats.record(DateTime.now());
    return next;
  }

  static Future<void> reset() => setCount(0);

  static Future<void> setTarget(int value) async {
    target.value = value;
    await AppStorage.setInt(K.tasbihTarget, value);
  }

  static Future<void> setPhraseIndex(int value, int phraseCount) async {
    phraseIndex.value = value;
    await AppStorage.setInt(K.tasbihPhrase, value);
    await AppStorage.setInt('tasbih.phraseCount', phraseCount);
  }

  /// بيختار ذكر من المكتبة ويظبط الهدف على عدده المستحب.
  static Future<void> setDhikr(TasbihDhikr dhikr) async {
    if (dhikr.id.startsWith('my:')) {
      custom.value = dhikr;
      await AppStorage.setString(_kDhikr, dhikr.id);
      await setTarget(dhikr.count);
      return;
    }
    custom.value = null;
    final int index = tasbihLibrary.indexOf(dhikr);
    dhikrIndex.value = index < 0 ? 0 : index;
    await AppStorage.setString(_kDhikr, dhikr.id);
    // الأربعة الأولى هي أذكار التسبيح المعروفة، فالكارت السريع في الرئيسية
    // بيفضل متوافق مع الاختيار.
    if (dhikrIndex.value < 4) {
      await setPhraseIndex(dhikrIndex.value, 4);
    }
    await setTarget(dhikr.count);
  }

  static Future<void> setSound(bool value) async {
    sound.value = value;
    await AppStorage.setBool(_kSound, value);
  }

  /// خامة المسبحة (أسود ملكي، رخام، زمردي، خشب).
  static Future<void> setMaterial(TasbihMaterial value) async {
    material.value = value;
    await AppStorage.setString(_kMaterial, value.id);
  }

  static Future<void> setHaptic(bool value) async {
    haptic.value = value;
    await AppStorage.setBool(_kHaptic, value);
  }

  /// يضبط التذكير اليومي («HH:mm») أو يوقفه بالنص الفاضي.
  static Future<void> setReminder(String value) async {
    reminder.value = value;
    await AppStorage.setString(_kReminder, value);
    await _syncReminder(value);
  }

  static Future<void> _syncReminder(String value) async {
    if (value.isEmpty) {
      await NotificationBridge.syncTasbihReminder(enabled: false);
      return;
    }
    final List<String> parts = value.split(':');
    if (parts.length != 2) return;
    final int? hour = int.tryParse(parts[0]);
    final int? minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return;
    await NotificationBridge.syncTasbihReminder(
      enabled: true,
      hour: hour,
      minute: minute,
    );
  }
}
