// الفهرس اللي بيحدد روابط صفحات المصحف والأذان بيتحمّل من مستودع عام غير
// موثّق. البصمة المثبّتة في التطبيق هي اللي بتخلي حد تاني ما يقدرش يغيّر
// اللي كل المستخدمين بينزّلوه.

import 'package:deen/features/prayer/adhan_library.dart';
import 'package:deen/features/quran/mushaf_page_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('بصمات الفهارس مثبّتة وبتشبه شكل sha256', () {
    final RegExp hex = RegExp(r'^[0-9a-f]{64}$');
    expect(MushafPageStore.indexV2Sha256, matches(hex));
    expect(MushafPageStore.indexPlainSha256, matches(hex));
    expect(AdhanLibrary.indexSha256, matches(hex));
    // فهرسين مختلفين ما ينفعش يكونوا نفس البصمة.
    expect(MushafPageStore.indexV2Sha256,
        isNot(MushafPageStore.indexPlainSha256));
  });
}
