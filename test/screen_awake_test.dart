import 'package:deen/core/screen_awake.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() async {
    await ScreenAwake.releaseAll();
  });

  test('مسكة واحدة بتمسك الشاشة، وتسييبها بيسيبها', () async {
    expect(ScreenAwake.isHeld, isFalse);
    await ScreenAwake.hold('reading');
    expect(ScreenAwake.isHeld, isTrue);
    await ScreenAwake.release('reading');
    expect(ScreenAwake.isHeld, isFalse);
  });

  test('إيقاف التلاوة ما بيطفيش شاشة اللي لسه بيقرأ', () async {
    await ScreenAwake.hold('reading');
    await ScreenAwake.hold('playback');
    await ScreenAwake.release('playback');
    expect(ScreenAwake.isHeld, isTrue, reason: 'القراءة لسه ماسكة');
    await ScreenAwake.release('reading');
    expect(ScreenAwake.isHeld, isFalse);
  });

  test('تسييب مسكة مش موجودة ما بيغيّرش حاجة', () async {
    await ScreenAwake.hold('reading');
    await ScreenAwake.release('nothing');
    expect(ScreenAwake.isHeld, isTrue);
  });
}
