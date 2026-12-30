import 'dart:async';

import 'package:deen/features/qibla/qibla_accuracy.dart';
import 'package:deen/features/qibla/qibla_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qibla_math/qibla_math.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// صفوف من ملف القيم الرسمي WMM2025_TestValues.txt (NOAA/NCEI، من
/// WMM2025COF.zip): السنة، الارتفاع كم، خط العرض، خط الطول، الانحراف،
/// الميل، H، X، Y، Z، F.
const List<List<double>> _noaaRows = <List<double>>[
  <double>[2025.0, 28, 89, -121, -99.77, 88.47, 1504.298146, -255.388723, -1482.460628, 56194.288771, 56214.419888],
  <double>[2025.0, 65, 43, 93, 0.50, 64.10, 24300.764692, 24299.852822, 210.517066, 50037.923998, 55626.621348],
  <double>[2025.5, 63, 26, 81, 0.51, 41.07, 34803.980117, 34802.613433, 308.431881, 30332.056989, 46166.554053],
  <double>[2025.5, 69, 38, -144, 12.93, 56.97, 23096.337032, 22510.804524, 5167.636206, 35525.990264, 42373.774537],
  <double>[2026.0, 69, 23, 63, 1.17, 35.92, 34565.858527, 34558.605297, 708.078839, 25043.405885, 42684.549360],
  <double>[2026.5, 43, 17, 52, 1.19, 23.95, 36002.676553, 35994.907968, 747.876551, 15990.895993, 39394.180708],
  <double>[2026.5, 12, 33, -145, 11.96, 52.51, 24672.289649, 24136.839639, 5112.225422, 32162.934508, 40536.110231],
  <double>[2026.5, 19, 29, 66, 2.24, 46.04, 32749.959268, 32725.000691, 1278.343380, 33958.454002, 47177.711160],
];

const double _cairoLat = 30.0444;
const double _cairoLng = 31.2357;

void main() {
  group('اتجاه القبلة', () {
    // القيم دي محسوبة بحساب مستقل (صيغة initial bearing على الكرة) مش من
    // مكتبة qibla_math، عشان الاختبار ما يختبرش المكتبة بنفسها.
    test('يطابق حساب مستقل لست مدن', () {
      final Map<String, (double, double, double)> cases =
          <String, (double, double, double)>{
        'القاهرة': (30.0444, 31.2357, 136.137),
        'لندن': (51.5074, -0.1278, 118.987),
        'نيويورك': (40.7128, -74.0060, 58.482),
        'الجزائر': (36.7538, 3.0588, 105.410),
        'جاكرتا': (-6.2088, 106.8456, 295.152),
      };
      cases.forEach((String name, (double, double, double) c) {
        expect(qiblaBearing(c.$1, c.$2), closeTo(c.$3, 0.01), reason: name);
      });
    });

    test('من الكعبة نفسها الاتجاه غير معرّف ويرجع صفر', () {
      expect(qiblaBearing(kaabaLatitude, kaabaLongitude), closeTo(0, 1e-9));
    });

    test('المسافة للكعبة من القاهرة ~ 1290 كم', () {
      final double km = qiblaDistanceKm(_cairoLat, _cairoLng);
      expect(km, closeTo(1290, 30));
    });
  });

  group('WMM2025 ضد قيم NOAA الرسمية', () {
    for (int i = 0; i < _noaaRows.length; i++) {
      final List<double> row = _noaaRows[i];
      test('صف ${i + 1}: ${row[2]}° / ${row[3]}° سنة ${row[0]}', () {
        final GeomagneticField field = WorldMagneticModel.wmm2025.calculate(
          latitude: row[2],
          longitude: row[3],
          heightKm: row[1],
          decimalYear: row[0],
        );
        expect(field.declination, closeTo(row[4], 0.01));
        expect(field.inclination, closeTo(row[5], 0.01));
        expect(field.horizontalIntensity, closeTo(row[6], 0.1));
        expect(field.north, closeTo(row[7], 0.1));
        expect(field.east, closeTo(row[8], 0.1));
        expect(field.down, closeTo(row[9], 0.1));
        expect(field.totalIntensity, closeTo(row[10], 0.1));
      });
    }
  });

  group('تصنيف الدقة', () {
    QiblaQuality classify({
      int samples = 20,
      double? ratio = 1.0,
      double jitter = 1.0,
      double pitch = 0.0,
      bool weak = false,
    }) =>
        classifyQiblaQuality(
          samples: samples,
          fieldRatio: ratio,
          jitterDeg: jitter,
          pitchDeg: pitch,
          horizontalFieldTooWeak: weak,
        );

    test('قراية مستقرة = دقة عالية', () {
      expect(classify().accuracy, QiblaAccuracy.good);
      expect(classify().hint, QiblaHint.none);
    });

    test('أقل من عدد القرايات المطلوب = بنقرأ', () {
      expect(classify(samples: 3).accuracy, QiblaAccuracy.unknown);
      expect(classify(samples: 3).hint, QiblaHint.warmingUp);
    });

    test('مجال أقوى من المتوقع بكتير = تدخّل معدني', () {
      final QiblaQuality q = classify(ratio: 1.9);
      expect(q.accuracy, QiblaAccuracy.poor);
      expect(q.hint, QiblaHint.moveFromMetal);
    });

    test('مجال أضعف من المتوقع بكتير = تدخّل معدني', () {
      expect(classify(ratio: 0.4).hint, QiblaHint.moveFromMetal);
    });

    test('اهتزاز شديد = معايرة بحركة ٨', () {
      final QiblaQuality q = classify(jitter: 12);
      expect(q.accuracy, QiblaAccuracy.poor);
      expect(q.hint, QiblaHint.calibrateFigureEight);
    });

    test('اهتزاز متوسط = دقة متوسطة', () {
      expect(classify(jitter: 5).accuracy, QiblaAccuracy.fair);
    });

    test('الموبايل مايل = اطلب تخلّيه أفقي', () {
      final QiblaQuality q = classify(pitch: 55);
      expect(q.accuracy, QiblaAccuracy.fair);
      expect(q.hint, QiblaHint.holdFlat);
    });

    test('منطقة مجالها الأفقي ضعيف = البوصلة مش موثوقة', () {
      final QiblaQuality q = classify(weak: true);
      expect(q.accuracy, QiblaAccuracy.unavailable);
      expect(q.hint, QiblaHint.unsupported);
    });
  });

  group('الكنترولر مع مستشعرات محقونة', () {
    late StreamController<AccelerometerEvent> accel;
    late StreamController<MagnetometerEvent> mag;
    late QiblaController controller;
    final DateTime ts = DateTime.utc(2026, 12, 28);

    setUp(() {
      accel = StreamController<AccelerometerEvent>();
      mag = StreamController<MagnetometerEvent>();
      controller = QiblaController(
        latitude: _cairoLat,
        longitude: _cairoLng,
        now: ts,
        accelerometerStream: accel.stream,
        magnetometerStream: mag.stream,
      )..start();
    });

    tearDown(() async {
      controller.dispose();
      await accel.close();
      await mag.close();
    });

    Future<void> feed({
      required double magX,
      required double magY,
      required double magZ,
      int times = 20,
    }) async {
      for (int i = 0; i < times; i++) {
        accel.add(AccelerometerEvent(0, 0, 9.81, ts));
        mag.add(MagnetometerEvent(magX, magY, magZ, ts));
        await Future<void>.delayed(Duration.zero);
      }
    }

    test('الموبايل أفقي وأعلى الشاشة ناحية الشمال المغناطيسي = اتجاه 0', () async {
      await feed(magX: 0, magY: 40, magZ: -30);
      expect(controller.state.magneticHeading, closeTo(0, 1));
    });

    test('الموبايل متلف ٩٠° = اتجاه 90 وتصحيح الانحراف مطبّق', () async {
      await feed(magX: -40, magY: 0, magZ: -30);
      expect(controller.state.magneticHeading, closeTo(90, 1));
      final double declination = controller.state.declination!;
      expect(controller.state.trueHeading,
          closeTo(normalizeDegrees(90 + declination), 1));
      expect(
        controller.state.needleAngle,
        closeTo(
          normalizeDegrees(controller.state.qiblaBearing! -
              controller.state.trueHeading!),
          1,
        ),
      );
      expect(controller.state.quality.accuracy, QiblaAccuracy.good);
    });

    test('مجال ٨٠ ميكروتسلا = تدخّل معدني وقراية مش موثوقة', () async {
      await feed(magX: -64, magY: 0, magZ: -48);
      expect(controller.state.quality.accuracy, QiblaAccuracy.poor);
      expect(controller.state.quality.hint, QiblaHint.moveFromMetal);
      expect(controller.state.quality.isTrustworthy, isFalse);
    });

    test('قراية متذبذبة = اهتزاز ومش موثوقة', () async {
      for (int i = 0; i < 20; i++) {
        accel.add(AccelerometerEvent(0, 0, 9.81, ts));
        // شمال تارة وشرق تارة — اهتزاز ٤٥° تقريبًا.
        mag.add(i.isEven
            ? MagnetometerEvent(0, 40, -30, ts)
            : MagnetometerEvent(-40, 0, -30, ts));
        await Future<void>.delayed(Duration.zero);
      }
      expect(controller.state.quality.accuracy, QiblaAccuracy.poor);
      expect(controller.state.quality.hint, QiblaHint.calibrateFigureEight);
    });
  });

  test('قيم القاهرة المرجعية (انحراف ومجال متوقع)', () {
    final GeomagneticField field = WorldMagneticModel.wmm2025.calculate(
      latitude: _cairoLat,
      longitude: _cairoLng,
      decimalYear: decimalYear(DateTime.utc(2026, 12, 28)),
    );
    // ignore: avoid_print
    print('Cairo declination ${field.declination.toStringAsFixed(2)}° '
        'F ${(field.totalIntensity / 1000).toStringAsFixed(1)} µT '
        'H ${(field.horizontalIntensity / 1000).toStringAsFixed(1)} µT');
    expect(field.declination, inInclusiveRange(3, 6));
    expect(field.totalIntensity / 1000, inInclusiveRange(40, 48));
  });
}
