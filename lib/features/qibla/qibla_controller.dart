import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:qibla_math/qibla_math.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'qibla_accuracy.dart';

/// قراية واحدة من البوصلة، جاهزة للعرض.
class QiblaState {
  const QiblaState({
    this.magneticHeading,
    this.trueHeading,
    this.qiblaBearing,
    this.needleAngle,
    this.declination,
    this.fieldMicroTesla,
    this.expectedMicroTesla,
    this.pitch,
    this.distanceKm,
    this.quality = const QiblaQuality(
      accuracy: QiblaAccuracy.unknown,
      hint: QiblaHint.warmingUp,
    ),
  });

  /// اتجاه أعلى الشاشة من الشمال المغناطيسي.
  final double? magneticHeading;

  /// نفس الاتجاه بعد تصحيح الانحراف المغناطيسي (الشمال الحقيقي).
  final double? trueHeading;

  /// اتجاه القبلة من الشمال الحقيقي عند موقع المستخدم.
  final double? qiblaBearing;

  /// الزاوية اللي تتلف بيها إبرة القبلة من أعلى الشاشة.
  final double? needleAngle;

  /// الانحراف المغناطيسي عند الموقع (بالدرجات، موجب شرق الشمال الحقيقي).
  final double? declination;

  /// قوة المجال المغناطيسي المقاسة.
  final double? fieldMicroTesla;

  /// قوة المجال المتوقعة من موديل WMM2025.
  final double? expectedMicroTesla;

  final double? pitch;
  final double? distanceKm;
  final QiblaQuality quality;

  bool get hasReading => trueHeading != null && needleAngle != null;

  /// هل الموبايل في اتجاه القبلة في حدود [toleranceDeg]؟
  bool isFacing([double toleranceDeg = 5]) {
    final double? angle = needleAngle;
    if (angle == null) return false;
    final double delta = signedAngleDifference(angle, 0).abs();
    return delta <= toleranceDeg;
  }

  QiblaState copyWith({
    double? magneticHeading,
    double? trueHeading,
    double? qiblaBearing,
    double? needleAngle,
    double? declination,
    double? fieldMicroTesla,
    double? expectedMicroTesla,
    double? pitch,
    double? distanceKm,
    QiblaQuality? quality,
  }) {
    return QiblaState(
      magneticHeading: magneticHeading ?? this.magneticHeading,
      trueHeading: trueHeading ?? this.trueHeading,
      qiblaBearing: qiblaBearing ?? this.qiblaBearing,
      needleAngle: needleAngle ?? this.needleAngle,
      declination: declination ?? this.declination,
      fieldMicroTesla: fieldMicroTesla ?? this.fieldMicroTesla,
      expectedMicroTesla: expectedMicroTesla ?? this.expectedMicroTesla,
      pitch: pitch ?? this.pitch,
      distanceKm: distanceKm ?? this.distanceKm,
      quality: quality ?? this.quality,
    );
  }
}

/// بيجمع المستشعرات ويحوّلها لقراية قبلة + حالة دقة.
///
/// كل الحسابات جوه [qibla_math] (WMM2025 للانحراف المغناطيسي، وحساب الميل
/// زي Android's getRotationMatrix)، والتصنيف في [classifyQiblaQuality] —
/// فالحاجة الوحيدة اللي جاية من الجهاز هي القرايات الخام.
class QiblaController extends ChangeNotifier {
  QiblaController({
    required this.latitude,
    required this.longitude,
    DateTime? now,
    this.accelerometerStream,
    this.magnetometerStream,
    this.screenRotation = ScreenRotation.rotation0,
  }) {
    _prepareLocationMath(now ?? DateTime.now());
  }

  final double latitude;
  final double longitude;

  /// مصادر القراية. بتتحقن في الاختبارات؛ ولو فاضية بنقرأ من مستشعرات
  /// الجهاز في [start].
  final Stream<AccelerometerEvent>? accelerometerStream;
  final Stream<MagnetometerEvent>? magnetometerStream;

  /// دوران الشاشة (بورتريه/لاندسكيب) — بيأثر على اتجاه أعلى الشاشة.
  ScreenRotation screenRotation;

  StreamSubscription<AccelerometerEvent>? _accelSub;
  StreamSubscription<MagnetometerEvent>? _magSub;

  AccelerometerEvent? _lastAccel;
  MagnetometerEvent? _lastMag;

  final CircularEma _smoother = CircularEma(alpha: 0.25);
  final List<double> _history = <double>[];
  double? _fieldMicroTesla;

  bool _disposed = false;
  bool _started = false;

  /// المنطقة مجالها الأفقي ضعيف جدًا (مناطق البوصلة الميتة في WMM).
  bool _weakHorizontalField = false;

  QiblaState state = const QiblaState();

  void _prepareLocationMath(DateTime now) {
    final double bearing = qiblaBearing(latitude, longitude);
    final double km = qiblaDistanceKm(
      latitude,
      longitude,
      method: DistanceMethod.vincenty,
    );

    double? declination;
    double? expected;
    try {
      final GeomagneticField field = WorldMagneticModel.wmm2025.calculate(
        latitude: latitude,
        longitude: longitude,
        decimalYear: decimalYear(now),
        allowOutsideValidityPeriod: true,
      );
      declination = field.declination;
      expected = field.totalIntensity / 1000.0; // nT → µT
      _weakHorizontalField =
          field.compassReliability == CompassReliability.unreliable;
    } catch (_) {
      // لو الموديل رفض التاريخ، بنكمل من غير تصحيح الانحراف — والشاشة
      // بتقول للمستخدم إن التصحيح مش متاح.
      declination = null;
    }

    state = QiblaState(
      qiblaBearing: bearing,
      declination: declination,
      expectedMicroTesla: expected,
      distanceKm: km,
      quality: QiblaQuality(
        accuracy: _weakHorizontalField
            ? QiblaAccuracy.unavailable
            : QiblaAccuracy.unknown,
        hint: _weakHorizontalField
            ? QiblaHint.unsupported
            : QiblaHint.warmingUp,
      ),
    );
  }

  /// بيبدأ قراءة المستشعرات. الـ streams ممكن تت inject في الاختبارات.
  void start() {
    if (_started) return;
    _started = true;
    final Stream<AccelerometerEvent> accel = accelerometerStream ??
        accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval);
    final Stream<MagnetometerEvent> mag = magnetometerStream ??
        magnetometerEventStream(samplingPeriod: SensorInterval.uiInterval);

    _accelSub = accel.listen(
      (AccelerometerEvent event) {
        _lastAccel = event;
        _recompute();
      },
      onError: (Object _) => _fail(QiblaHint.noSensor),
    );
    _magSub = mag.listen(
      (MagnetometerEvent event) {
        _lastMag = event;
        _fieldMicroTesla = math.sqrt(
          event.x * event.x + event.y * event.y + event.z * event.z,
        );
        _recompute();
      },
      onError: (Object _) => _fail(QiblaHint.noSensor),
    );
  }

  void setScreenRotation(ScreenRotation rotation) {
    if (rotation == screenRotation) return;
    screenRotation = rotation;
    _recompute();
  }

  void _fail(QiblaHint hint) {
    state = state.copyWith(
      quality: QiblaQuality(
        accuracy: QiblaAccuracy.unavailable,
        hint: hint,
        fieldRatio: state.quality.fieldRatio,
      ),
    );
    _notify();
  }

  void _recompute() {
    final AccelerometerEvent? accel = _lastAccel;
    final MagnetometerEvent? mag = _lastMag;
    if (accel == null || mag == null) return;

    final TiltHeading? tilt = tiltCompensatedHeading(
      accelerometer: (x: accel.x, y: accel.y, z: accel.z),
      magnetometer: (x: mag.x, y: mag.y, z: mag.z),
      screenRotation: screenRotation,
    );
    if (tilt == null) return;

    final double smoothed = _smoother.add(tilt.heading);
    _history.add(tilt.heading);
    if (_history.length > 24) _history.removeAt(0);
    final double jitter = _jitterOf(_history);

    final double? declination = state.declination;
    final double? qibla = state.qiblaBearing;
    final double trueHeading = declination == null
        ? smoothed
        : trueHeadingFromMagnetic(smoothed, declination);

    final double? expected = state.expectedMicroTesla;
    final double? ratio = (expected == null || expected == 0 || _fieldMicroTesla == null)
        ? null
        : _fieldMicroTesla! / expected;

    final QiblaQuality quality = classifyQiblaQuality(
      samples: _history.length,
      fieldRatio: ratio,
      jitterDeg: jitter,
      pitchDeg: tilt.pitch,
      horizontalFieldTooWeak: _weakHorizontalField,
    );

    state = QiblaState(
      magneticHeading: smoothed,
      trueHeading: trueHeading,
      qiblaBearing: qibla,
      needleAngle: qibla == null
          ? null
          : qiblaNeedleAngle(trueHeading: trueHeading, qiblaBearing: qibla),
      declination: declination,
      fieldMicroTesla: _fieldMicroTesla,
      expectedMicroTesla: expected,
      pitch: tilt.pitch,
      distanceKm: state.distanceKm,
      quality: quality,
    );
    _notify();
  }

  /// متوسط الانحراف المطلق عن متوسط الاتجاه — مقياس بسيط للاهتزاز.
  static double _jitterOf(List<double> headings) {
    if (headings.length < 2) return 0;
    final double? mean = circularMean(headings);
    if (mean == null) return 180;
    double total = 0;
    for (final double heading in headings) {
      total += signedAngleDifference(heading, mean).abs();
    }
    return total / headings.length;
  }

  void _notify() {
    if (_disposed) return;
    notifyListeners();
  }

  /// بيوقف المستشعرات من غير ما يهدّ الحالة: بنستخدمها لما التاب يخفى
  /// أو التطبيق يروح للخلفية. من غيرها المستشعرين بيفضلوا شغالين على 16ms
  /// من أول فتح التطبيق حتى لو المستخدم واقف في تاب تاني.
  void stop() {
    if (!_started) return;
    _started = false;
    _accelSub?.cancel();
    _magSub?.cancel();
    _accelSub = null;
    _magSub = null;
  }

  @override
  void dispose() {
    _disposed = true;
    _accelSub?.cancel();
    _magSub?.cancel();
    super.dispose();
  }
}
