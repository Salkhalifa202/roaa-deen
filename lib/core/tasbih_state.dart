import 'package:material_ui/material_ui.dart';

import 'storage.dart';

/// حالة المسبحة: العدّاد والهدف والذكر المختار، مشتركة بين الشاشة الرئيسية
/// وشاشة المسبحة، ومحفوظة كلها من مكان واحد (مش من جوه الويدجتس).
class TasbihState {
  const TasbihState._();

  static const List<int> targets = <int>[33, 99, 100, 1000];

  static final ValueNotifier<int> count = ValueNotifier<int>(0);
  static final ValueNotifier<int> target = ValueNotifier<int>(33);
  static final ValueNotifier<int> phraseIndex = ValueNotifier<int>(0);

  static void load() {
    count.value = AppStorage.getInt(K.tasbihCount);
    final savedTarget = AppStorage.getInt(K.tasbihTarget, 33);
    target.value = targets.contains(savedTarget) ? savedTarget : 33;
    phraseIndex.value = AppStorage.getInt(K.tasbihPhrase)
        .clamp(0, AppStorage.getInt('tasbih.phraseCount', 4) - 1);
  }

  static Future<void> setCount(int value) async {
    count.value = value;
    await AppStorage.setInt(K.tasbihCount, value);
  }

  static Future<int> increment() async {
    final next = count.value + 1;
    await setCount(next);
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
}
