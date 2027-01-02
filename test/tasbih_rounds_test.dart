import 'package:deen/core/tasbih_state.dart';
import 'package:deen/core/storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// الجولات بتتحسب من العدد الكلي: كل ما يوصل الهدف بتزيد واحدة.
void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
    await TasbihState.setTarget(33);
    await TasbihState.reset();
  });

  test('الجولات بتزيد عند الهدف وبتتحسب صح في النص', () async {
    expect(TasbihState.count.value ~/ TasbihState.target.value, 0);
    for (int i = 0; i < 33; i++) {
      await TasbihState.increment();
    }
    expect(TasbihState.count.value, 33);
    expect(TasbihState.count.value ~/ TasbihState.target.value, 1);
    for (int i = 0; i < 33; i++) {
      await TasbihState.increment();
    }
    expect(TasbihState.count.value ~/ TasbihState.target.value, 2);
  });

  test('إعادة الضبط بتصفّر الجولات كمان', () async {
    await TasbihState.setCount(70);
    expect(TasbihState.count.value ~/ TasbihState.target.value, 2);
    await TasbihState.reset();
    expect(TasbihState.count.value ~/ TasbihState.target.value, 0);
  });
}
