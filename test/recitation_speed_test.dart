import 'package:deen/features/quran/quran_audio_player.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('سرعة التلاوة بتلف على الأربع سرعات وبترجع للأول', () {
    expect(kRecitationSpeeds, <double>[0.75, 1, 1.25, 1.5]);
    expect(nextRecitationSpeed(0.75), 1);
    expect(nextRecitationSpeed(1), 1.25);
    expect(nextRecitationSpeed(1.25), 1.5);
    expect(nextRecitationSpeed(1.5), 0.75);
  });

  test('قيمة غريبة بترجع لأول سرعة، مش بتعلّق الزرار', () {
    expect(nextRecitationSpeed(2.0), 0.75);
    expect(nextRecitationSpeed(0), 0.75);
  });
}
