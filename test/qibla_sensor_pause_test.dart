// مستشعرات القبلة لازم تقف لما التاب يخفى أو التطبيق يروح للخلفية.
// الشل بيبني كل التابات مع بعض في IndexedStack، فمن غير stop() المستشعرين
// بيفضلوا شغالين على 16ms من أول فتح التطبيق.

import 'dart:async';
import 'package:deen/features/qibla/qibla_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sensors_plus/sensors_plus.dart';

void main() {
  test('stop() بيفصل المستشعرين، وstart() بيرجّعهم', () async {
    final StreamController<AccelerometerEvent> accel =
        StreamController<AccelerometerEvent>.broadcast();
    final StreamController<MagnetometerEvent> mag =
        StreamController<MagnetometerEvent>.broadcast();
    addTearDown(accel.close);
    addTearDown(mag.close);

    final QiblaController controller = QiblaController(
      latitude: 30.0,
      longitude: 31.2,
      accelerometerStream: accel.stream,
      magnetometerStream: mag.stream,
    );
    addTearDown(controller.dispose);

    int updates = 0;
    controller.addListener(() => updates++);

    controller.start();
    expect(accel.hasListener, isTrue, reason: 'المستشعر ما اتوصلش أصلًا');
    expect(mag.hasListener, isTrue);

    accel.add(AccelerometerEvent(0, 0, 9.8, DateTime.now()));
    mag.add(MagnetometerEvent(20, 0, 40, DateTime.now()));
    await Future<void>.delayed(Duration.zero);
    expect(updates, greaterThan(0));

    controller.stop();
    expect(accel.hasListener, isFalse, reason: 'المستشعر فضل شغال بعد stop');
    expect(mag.hasListener, isFalse);

    final int after = updates;
    accel.add(AccelerometerEvent(0, 0, 9.8, DateTime.now()));
    mag.add(MagnetometerEvent(20, 0, 40, DateTime.now()));
    await Future<void>.delayed(Duration.zero);
    expect(updates, after, reason: 'لسه بيقرا مستشعرات وهو واقف');

    controller.start();
    expect(accel.hasListener, isTrue);
  });
}
