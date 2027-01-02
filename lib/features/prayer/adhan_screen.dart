import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../core/notifications.dart';
import '../../core/settings_controller.dart';
import '../../core/strings.dart';
import '../../theme/app_theme.dart';
import '../../widgets/brand_mark.dart';
import 'adhan_background.dart';
import 'adhan_library.dart';
import 'adhan_sounds.dart';
import 'prayer_service.dart';

/// شاشة الأذان: نفس الشاشة اللي إشعار الأذان بيفتحها.
///
/// المعاينة من الإعدادات بتفتح الشاشة دي بنفس الصوت المختار، فالصوت والشكل
/// اللي بيتجرّبوا هما اللي هيحصلوا وقت الصلاة فعلًا — مش نسخة تانية.
class AdhanScreen extends StatefulWidget {
  const AdhanScreen({
    super.key,
    required this.prayerKey,
    required this.prayerLabel,
    required this.timeLabel,
    this.playSound = true,
    this.now,
  });

  final String prayerKey;
  final String prayerLabel;
  final String timeLabel;

  /// المعاينة من الإعدادات بتشغّل الصوت؛ الفتح من الإشعار بيسيبه شغّال
  /// زي ما هو بدل ما يبدأه من الأول.
  final bool playSound;

  /// وقت ثابت للصور (golden) بدل الساعة الحقيقية.
  final DateTime? now;

  static Future<void> open(
    BuildContext context, {
    required String prayerKey,
    required String prayerLabel,
    required String timeLabel,
    bool playSound = true,
  }) {
    return Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        opaque: true,
        transitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, _, _) => AdhanScreen(
          prayerKey: prayerKey,
          prayerLabel: prayerLabel,
          timeLabel: timeLabel,
          playSound: playSound,
        ),
      ),
    );
  }

  @override
  State<AdhanScreen> createState() => _AdhanScreenState();
}

class _AdhanScreenState extends State<AdhanScreen> {
  bool _muted = false;

  @override
  void initState() {
    super.initState();
    if (widget.playSound) {
      _start();
    }
  }

  Future<void> _start() async {
    final SettingsController settings = SettingsController.instance;
    if (!settings.adhanSound) return;
    final AdhanSound sound =
        adhanSoundById(settings.adhanSoundIdFor(widget.prayerKey));
    final String asset = sound.isLocal
        ? (settings.adhanLocalUri ?? '')
        : sound.remote
            ? (await AdhanLibrary.instance.localPath(sound) ?? '')
            : sound.asset;
    if (asset.isEmpty) return;
    await NotificationBridge.previewSound(asset);
  }

  /// كتم الصوت بيسيب الشاشة والدعاء زي ما هما — الصوت بس هو اللي بيقف.
  Future<void> _toggleMute() async {
    final bool next = !_muted;
    setState(() => _muted = next);
    await NotificationBridge.muteSound(next);
  }

  Future<void> _stop() async {
    await NotificationBridge.stopSound();
    if (mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final SettingsController settings = SettingsController.instance;
    final PrayerLocation location = PrayerService.savedOrDefault();
    final DateTime now = widget.now ?? DateTime.now();
    // البلد بتظهر بس لو الموقع حقيقي؛ مدينة غلط على شاشة صلاة أسوأ من
    // مفيش مدينة.
    final String? city = location.isFallback ? null : location.label;

    return Scaffold(
      body: AdhanBackdrop(
        backgroundId: settings.adhanBackgroundId,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 22),
            child: Column(
              children: <Widget>[
                const BrandMark(size: 34),
                const SizedBox(height: 8),
                Text(
                  S.appTitle,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.secondary,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 10),
                if (city != null)
                  Text(
                    city,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                Text(
                  hijriLabel(now),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                _MihrabFrame(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 34),
                        child: Text(
                          '${S.adhanNow} ${widget.prayerLabel}',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        widget.timeLabel,
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _DuaCard(text: S.adhanDua),
                if (widget.playSound)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      S.adhanPreviewNote,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                const Spacer(),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _stop,
                        icon: const Icon(Icons.stop_rounded),
                        label: const Text(S.adhanScreenStop),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    IconButton.filledTonal(
                      tooltip: _muted ? S.adhanUnmute : S.adhanMute,
                      onPressed: _toggleMute,
                      icon: Icon(
                        _muted
                            ? Icons.volume_off_rounded
                            : Icons.volume_up_rounded,
                      ),
                      style: IconButton.styleFrom(
                        minimumSize: const Size(52, 52),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// إطار المحراب: قوس مدبّب بخطين ذهبيين وتوهّج وراه.
class _MihrabFrame extends StatelessWidget {
  const _MihrabFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Color gold = Theme.of(context).colorScheme.secondary;
    return SizedBox(
      height: math.min(330, MediaQuery.sizeOf(context).height * 0.55),
      child: CustomPaint(
        painter: _MihrabPainter(gold: gold),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(26, 104, 26, 46),
          child: child,
        ),
      ),
    );
  }
}

class _MihrabPainter extends CustomPainter {
  _MihrabPainter({required this.gold});

  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double inset = 10;
    final double shoulder = h * 0.46;

    // توهّج خفيف جوه الإطار.
    final Paint glow = Paint()
      ..shader = _radial(
        center: Offset(w / 2, h * 0.42),
        radius: w * 0.55,
        colors: <Color>[
          gold.withValues(alpha: 0.16),
          gold.withValues(alpha: 0.0),
        ],
      );
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), glow);

    Path arch(double dx, double topInset) => Path()
      ..moveTo(inset + dx, h - inset - topInset)
      ..lineTo(inset + dx, shoulder)
      ..quadraticBezierTo(inset + dx, h * 0.22, w / 2, h * 0.10 + topInset)
      ..quadraticBezierTo(
        w - inset - dx,
        h * 0.22,
        w - inset - dx,
        shoulder,
      )
      ..lineTo(w - inset - dx, h - inset - topInset);

    canvas.drawPath(
      arch(0, 0),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = gold.withValues(alpha: 0.55),
    );
    canvas.drawPath(
      arch(8, 8),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = gold.withValues(alpha: 0.32),
    );
    // قاعدة المحراب.
    canvas.drawLine(
      Offset(inset, h - inset),
      Offset(w - inset, h - inset),
      Paint()
        ..strokeWidth = 1.6
        ..color = gold.withValues(alpha: 0.45),
    );
  }

  ui.Shader _radial({
    required Offset center,
    required double radius,
    required List<Color> colors,
  }) {
    return ui.Gradient.radial(center, radius, colors);
  }

  @override
  bool shouldRepaint(_MihrabPainter oldDelegate) => oldDelegate.gold != gold;
}

/// كارت الدعاء: نص المستخدم بالحرف، بحجم يبيّن التشكيل من غير ما يتلخبط.
class _DuaCard extends StatelessWidget {
  const _DuaCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      elevation: 0,
      // كارت معتم: خطوط الزخرفة في الخلفية كانت بتعدّي من ورا النص.
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: theme.colorScheme.secondary.withValues(alpha: 0.35)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Text(
          text,
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: TextStyle(
            fontFamily: AppTheme.uiFont,
            fontSize: 19,
            height: 2.2,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
