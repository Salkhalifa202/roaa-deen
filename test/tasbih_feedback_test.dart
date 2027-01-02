import 'package:deen/core/tasbih_state.dart';
import 'package:deen/core/storage.dart';
import 'package:deen/features/tasbih/tasbih_screen.dart';
import 'package:deen/theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// الصوت والاهتزاز: بنثبّت قناة النظام وبنشوف النداءات اللي بتوصلها من اللمسة
/// نفسها. الاختبار بيثبت إن النداء اتعمل (أو مااتعملش) — إن الجهاز نفسه
/// بيهتز أو بيصوّت ده مالوش لازمة جهاز، مش اختبار.
void main() {
  final List<MethodCall> calls = <MethodCall>[];

  setUp(() async {
    calls.clear();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
    TasbihState.load();
    await TasbihState.setTarget(33);
    await TasbihState.reset();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (MethodCall call) async {
      calls.add(call);
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  bool hapticsFired() => calls.any((MethodCall c) =>
      c.method == 'HapticFeedback.vibrate' &&
      c.arguments != 'HapticFeedbackType.none');
  bool soundFired() => calls.any((MethodCall c) => c.method == 'SystemSound.play');

  Future<void> tapCounter(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        builder: (BuildContext context, Widget? child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        ),
        home: const TasbihScreen(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byType(GestureDetector).first, warnIfMissed: false);
    await tester.pump();
  }

  testWidgets('الصوت والاهتزاز بيشتغلوا مع اللمسة لما الاتنين مفتوحين', (WidgetTester tester) async {
    await TasbihState.setSound(true);
    await TasbihState.setHaptic(true);
    await tapCounter(tester);
    expect(hapticsFired(), isTrue, reason: 'الاهتزاز لازم يتندّه من اللمسة');
    expect(soundFired(), isTrue, reason: 'الصوت لازم يتندّه من اللمسة');
  });

  testWidgets('الاتنين مقفولين: ولا نداء اهتزاز ولا صوت', (WidgetTester tester) async {
    await TasbihState.setSound(false);
    await TasbihState.setHaptic(false);
    await tapCounter(tester);
    expect(hapticsFired(), isFalse);
    expect(soundFired(), isFalse);
  });

  testWidgets('الصوت لوحده من غير اهتزاز', (WidgetTester tester) async {
    await TasbihState.setSound(true);
    await TasbihState.setHaptic(false);
    await tapCounter(tester);
    expect(hapticsFired(), isFalse);
    expect(soundFired(), isTrue);
  });

  test('الحالتين بيتحفظوا وبيرجعوا بعد إعادة التشغيل', () async {
    await TasbihState.setSound(false);
    await TasbihState.setHaptic(false);
    TasbihState.sound.value = true;   // قيمة في الذاكرة بس، من غير حفظ
    TasbihState.haptic.value = true;
    TasbihState.load();          // زي ما التطبيق بيعمل عند الفتح
    expect(TasbihState.sound.value, isFalse);
    expect(TasbihState.haptic.value, isFalse);
  });
}
