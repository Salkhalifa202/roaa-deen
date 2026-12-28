/// حالة دقة البوصلة.
///
/// الفكرة إن الشاشة ما تعرضش إبرة واثقة وهي مش واثقة: الدقة بتتحسب من
/// قرايات المستشعر نفسها — قوة المجال المغناطيسي مقارنة بالموديل العالمي
/// (WMM2025)، واهتزاز الاتجاه، وميل الموبايل — وبتظهر للمستخدم صريحة.
library;

/// درجة الثقة في القراية الحالية.
enum QiblaAccuracy {
  /// لسه مفيش قرايات كفاية.
  unknown,

  /// القراية مستقرة ومجالها زي المتوقع.
  good,

  /// القراية مقبولة بس فيها اهتزاز أو ميل.
  fair,

  /// القراية مش موثوقة: تدخّل معدني أو اهتزاز شديد.
  poor,

  /// المنطقة نفسها مجالها الأفقي ضعيف جدًا (مناطق البوصلة الميتة).
  unavailable,
}

/// الخطوة اللي المستخدم يعملها عشان يحسّن القراية.
enum QiblaHint {
  none,

  /// لسه بناخد قرايات.
  warmingUp,

  /// فيه حديد أو مغناطيس قريب بيشوّه المجال.
  moveFromMetal,

  /// المستشعر محتاج معايرة بحركة ٨.
  calibrateFigureEight,

  /// الموبايل مايل، فالاتجاه الأفقي مش دقيق.
  holdFlat,

  /// المنطقة مجالها ضعيف والبوصلية المغناطيسية مش موثوقة أصلًا.
  unsupported,

  /// الجهاز مفيهوش مستشعر مغناطيسي أو القراية فشلت.
  noSensor,
}

/// نتيجة تقييم جودة القراية.
class QiblaQuality {
  const QiblaQuality({
    required this.accuracy,
    required this.hint,
    this.fieldRatio,
  });

  final QiblaAccuracy accuracy;
  final QiblaHint hint;

  /// قوة المجال المقاسة ÷ المتوقعة من الموديل. ١٫٠ يعني مطابقة.
  final double? fieldRatio;

  bool get isTrustworthy =>
      accuracy == QiblaAccuracy.good || accuracy == QiblaAccuracy.fair;
}

/// أقل عدد قرايات قبل ما نحكم على الدقة.
const int kQiblaWarmupSamples = 12;

/// أقل اهتزاز (بالدرجات) بنعتبره ثبات.
const double kQiblaStableJitter = 3.5;

/// اهتزاز فوق الرقم ده يعني البوصلة محتاجة معايرة.
const double kQiblaPoorJitter = 8.0;

/// ميل الموبايل (بالدرجات) اللي فوقه بنطلب من المستخدم يخلّيه أفقي.
const double kQiblaFlatPitch = 30.0;

/// حدود مقبولة لنسبة قوة المجال المقاسة للمتوقعة.
const double kQiblaFieldRatioLow = 0.70;
const double kQiblaFieldRatioHigh = 1.35;

/// بيصنّف القراية الحالية. دالة نقية عشان تتختبر من غير مستشعرات.
QiblaQuality classifyQiblaQuality({
  required int samples,
  required double? fieldRatio,
  required double jitterDeg,
  required double pitchDeg,
  required bool horizontalFieldTooWeak,
}) {
  if (horizontalFieldTooWeak) {
    return const QiblaQuality(
      accuracy: QiblaAccuracy.unavailable,
      hint: QiblaHint.unsupported,
      fieldRatio: null,
    );
  }
  if (samples < kQiblaWarmupSamples) {
    return QiblaQuality(
      accuracy: QiblaAccuracy.unknown,
      hint: QiblaHint.warmingUp,
      fieldRatio: fieldRatio,
    );
  }

  final bool anomaly = fieldRatio != null &&
      (fieldRatio < kQiblaFieldRatioLow || fieldRatio > kQiblaFieldRatioHigh);
  final bool tilted = pitchDeg.abs() > kQiblaFlatPitch;

  if (anomaly) {
    return QiblaQuality(
      accuracy: QiblaAccuracy.poor,
      hint: QiblaHint.moveFromMetal,
      fieldRatio: fieldRatio,
    );
  }
  if (jitterDeg >= kQiblaPoorJitter) {
    return QiblaQuality(
      accuracy: QiblaAccuracy.poor,
      hint: QiblaHint.calibrateFigureEight,
      fieldRatio: fieldRatio,
    );
  }
  if (jitterDeg >= kQiblaStableJitter) {
    return QiblaQuality(
      accuracy: QiblaAccuracy.fair,
      hint: tilted ? QiblaHint.holdFlat : QiblaHint.calibrateFigureEight,
      fieldRatio: fieldRatio,
    );
  }
  if (tilted) {
    return QiblaQuality(
      accuracy: QiblaAccuracy.fair,
      hint: QiblaHint.holdFlat,
      fieldRatio: fieldRatio,
    );
  }
  return QiblaQuality(
    accuracy: QiblaAccuracy.good,
    hint: QiblaHint.none,
    fieldRatio: fieldRatio,
  );
}
