import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:qibla_math/qibla_math.dart';

import '../../core/arabic_digits.dart';
import '../../core/strings.dart';
import '../../theme/royal_ornament.dart';
import '../prayer/prayer_service.dart';
import 'qibla_accuracy.dart';
import 'qibla_compass.dart';
import 'qibla_controller.dart';

/// تبويب القبلة: بوصلة حقيقية من مستشعرات الجهاز، مع حالة دقة صريحة.
class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key, this.active = true});

  /// التاب ظاهر ولا لأ. الشل بيبني كل التابات مع بعض في IndexedStack،
  /// فمن غير العلم ده المستشعرات بتشتغل من أول فتح التطبيق.
  final bool active;

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen>
    with WidgetsBindingObserver {
  QiblaController? _controller;
  PrayerLocation _location = PrayerService.savedOrDefault();
  bool _locating = false;

  /// التطبيق في المقدمة ولا في الخلفية.
  bool _foreground = true;

  bool get _shouldListen => widget.active && _foreground;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startController(_location);
  }

  @override
  void didUpdateWidget(QiblaScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) _syncSensors();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _syncSensors();
  }

  void _syncSensors() {
    final QiblaController? controller = _controller;
    if (controller == null) return;
    if (_shouldListen) {
      controller.start();
    } else {
      controller.stop();
    }
  }

  void _startController(PrayerLocation location) {
    _controller?.dispose();
    final QiblaController controller = QiblaController(
      latitude: location.latitude,
      longitude: location.longitude,
    );
    controller.addListener(_onChange);
    _controller = controller;
    _syncSensors();
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  Future<void> _refreshLocation() async {
    setState(() => _locating = true);
    final PrayerLocation location = await PrayerService.locate();
    if (!mounted) return;
    setState(() {
      _location = location;
      _locating = false;
    });
    _startController(location);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.removeListener(_onChange);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final QiblaController? controller = _controller;
    final bool landscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    controller?.setScreenRotation(
      landscape ? ScreenRotation.rotation90 : ScreenRotation.rotation0,
    );
    return QiblaView(
      state: controller?.state ?? const QiblaState(),
      locationLabel: _location.label,
      isFallbackLocation: _location.isFallback,
      locating: _locating,
      onRefreshLocation: _refreshLocation,
    );
  }
}

/// الواجهة نفسها بدون مستشعرات — بتستقبل [QiblaState] جاهزة، عشان تتختبر
/// وتتصوّر من غير جهاز.
class QiblaView extends StatelessWidget {
  const QiblaView({
    super.key,
    required this.state,
    required this.locationLabel,
    required this.onRefreshLocation,
    this.isFallbackLocation = false,
    this.locating = false,
  });

  final QiblaState state;
  final String locationLabel;
  final bool isFallbackLocation;
  final bool locating;
  final Future<void> Function() onRefreshLocation;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool trustworthy = state.quality.isTrustworthy;
    final bool facing = state.hasReading && state.isFacing();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: <Widget>[
          Row(
            children: <Widget>[
              RoyalCartouche(title: S.navQibla),
              const Spacer(),
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.place_outlined,
                      size: 15,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        locationLabel,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: S.updateLocation,
                      visualDensity: VisualDensity.compact,
                      onPressed: locating ? null : onRefreshLocation,
                      icon: locating
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.refresh_rounded, size: 18),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (isFallbackLocation)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                S.locationFallbackNote,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          const SizedBox(height: 8),
          if (state.hasReading)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: QiblaCompass(
                trueHeading: state.trueHeading!,
                qiblaBearing: state.qiblaBearing ?? 0,
                muted: !trustworthy,
                facing: facing,
              ),
            )
          else
            _CompassPlaceholder(unavailable: state.quality.hint == QiblaHint.noSensor),
          const SizedBox(height: 16),
          if (state.hasReading) ...<Widget>[
            Center(
              child: Text(
                '${arabicNumber(state.qiblaBearing!.round())}°',
                // القراية الضعيفة ما بتاخدش عنوان كبير: الرقم مرجع،
                // مش حاجة نمشي وراها.
                style: (trustworthy
                        ? theme.textTheme.displaySmall
                        : theme.textTheme.headlineSmall)
                    ?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.secondary
                      .withValues(alpha: trustworthy ? 1 : 0.55),
                  height: 1.1,
                ),
              ),
            ),
            Center(
              child: Text(
                trustworthy ? S.qiblaBearingOf : S.qiblaBearingRef,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 8),
            // حالة الدقة الأول، والشرح بعدها — عشان الشرح يجاوب سؤال
            // المستخدم بدل ما يجيله قبل ما يعرف الحالة.
            Center(child: _AccuracyChip(quality: state.quality)),
            const SizedBox(height: 12),
            Center(
              child: _FacingLine(
                state: state,
                facing: facing,
                trustworthy: trustworthy,
              ),
            ),
            const SizedBox(height: 14),
          ],
          if (!state.hasReading)
            Center(child: _AccuracyChip(quality: state.quality)),
          const SizedBox(height: 18),
          _GuideCard(
            declination: state.declination,
            distanceKm: state.distanceKm,
            hint: _hintText(state.quality.hint),
          ),
        ],
      ),
    );
  }

  static String? _hintText(QiblaHint hint) {
    switch (hint) {
      case QiblaHint.none:
        return null;
      case QiblaHint.warmingUp:
        return S.qiblaHintWarmup;
      case QiblaHint.moveFromMetal:
        return S.qiblaHintMetal;
      case QiblaHint.calibrateFigureEight:
        return S.qiblaHintFigureEight;
      case QiblaHint.holdFlat:
        return S.qiblaHintFlat;
      case QiblaHint.unsupported:
        return S.qiblaHintUnsupported;
      case QiblaHint.noSensor:
        return S.qiblaHintNoSensor;
    }
  }
}

class _FacingLine extends StatelessWidget {
  const _FacingLine({
    required this.state,
    required this.facing,
    required this.trustworthy,
  });

  final QiblaState state;
  final bool facing;
  final bool trustworthy;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    if (!state.hasReading) return const SizedBox.shrink();
    // لو القراية مش موثوقة، مفيش «لف كذا درجة» — الزاوية نفسها هي الغلط.
    if (!trustworthy) {
      return Text(
        S.qiblaNeedBetterReading,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.82),
          height: 1.8,
        ),
      );
    }
    if (facing) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF7BD88F).withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          S.qiblaFacing,
          style: theme.textTheme.labelLarge?.copyWith(
            color: const Color(0xFF3F9A57),
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }
    final double turn = signedAngleDifference(state.needleAngle ?? 0, 0);
    final int degrees = turn.abs().round();
    if (degrees == 0) return const SizedBox.shrink();
    return Text(
      '${S.qiblaTurnRight} ${arabicNumber(degrees)} ${S.qiblaDegrees} '
      '${turn > 0 ? S.qiblaRight : S.qiblaLeft}',
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _CompassPlaceholder extends StatelessWidget {
  const _CompassPlaceholder({required this.unavailable});

  final bool unavailable;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: <Widget>[
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.colorScheme.secondary.withValues(alpha: 0.10),
            ),
            child: Icon(
              unavailable ? Icons.sensors_off_rounded : Icons.explore_rounded,
              size: 36,
              color: theme.colorScheme.secondary.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            unavailable ? S.qiblaHintNoSensor : S.qiblaReading,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _AccuracyChip extends StatelessWidget {
  const _AccuracyChip({required this.quality});

  final QiblaQuality quality;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final (Color color, String label) = switch (quality.accuracy) {
      QiblaAccuracy.good => (const Color(0xFF3F9A57), S.qiblaAccGood),
      QiblaAccuracy.fair => (const Color(0xFFC08A1E), S.qiblaAccFair),
      QiblaAccuracy.poor => (const Color(0xFFB4433C), S.qiblaAccPoor),
      QiblaAccuracy.unknown => (theme.colorScheme.onSurfaceVariant, S.qiblaAccUnknown),
      QiblaAccuracy.unavailable => (
          theme.colorScheme.onSurfaceVariant,
          S.qiblaAccUnavailable,
        ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          const SizedBox(width: 7),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({
    required this.declination,
    required this.distanceKm,
    this.hint,
  });

  final double? declination;
  final double? distanceKm;

  /// الخطوة المطلوبة دلوقتي — بتتحط جوه الكارت بدل ما تتكرر تحته.
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String declinationLine = declination == null
        ? S.qiblaNoDeclination
        : '${S.qiblaDeclination} ${_signed(declination!)} · ${S.qiblaTrueNorthNote}';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.explore_off_rounded,
                  size: 18,
                  color: theme.colorScheme.secondary,
                ),
                const SizedBox(width: 8),
                Text(
                  S.qiblaGuideTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (hint != null) ...<Widget>[
              Text(
                hint!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.secondary,
                  fontWeight: FontWeight.w600,
                  height: 1.8,
                ),
              ),
              const SizedBox(height: 8),
            ],
            // لو فيه خطوة مطلوبة بنقولها هي، مش بنكرر نفس الكلام مرتين.
            if (hint == null)
              Text(
                S.qiblaGuideBody,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.8,
                ),
              ),
            const SizedBox(height: 10),
            Text(
              declinationLine,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.7,
              ),
            ),
            if (distanceKm != null) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                '${S.qiblaDistanceToKaaba} '
                '${arabicNumber(distanceKm!.round())} ${S.qiblaKm}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// الانحراف بإشارته كان بيتقري «٤٫٨+» لأن علامة الزائد بتقف في الآخر في
  /// السياق العربي. فبنكتب الاتجاه بكلمة: «٤٫٨° شرقاً».
  static String _signed(double value) {
    final String magnitude = arabicDigits(value.abs().toStringAsFixed(1));
    return value >= 0 ? '$magnitude° شرقاً' : '$magnitude° غرباً';
  }
}
