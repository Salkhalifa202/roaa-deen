import 'package:material_ui/material_ui.dart';

import '../../core/notifications.dart';
import '../../core/settings_controller.dart';
import '../../core/strings.dart';
import 'adhan_background.dart';
import 'adhan_sounds.dart';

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
  });

  final String prayerKey;
  final String prayerLabel;
  final String timeLabel;

  /// المعاينة من الإعدادات بتشغّل الصوت؛ الفتح من الإشعار بيسيبه شغّال
  /// زي ما هو بدل ما يبدأه من الأول.
  final bool playSound;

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
    final String asset =
        sound.isLocal ? (settings.adhanLocalUri ?? '') : sound.asset;
    if (asset.isEmpty) return;
    await NotificationBridge.previewSound(asset);
  }

  Future<void> _stop() async {
    await NotificationBridge.stopSound();
    if (mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final SettingsController settings = SettingsController.instance;
    return Scaffold(
      body: AdhanBackdrop(
        backgroundId: settings.adhanBackgroundId,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 32, 28, 32),
            child: Column(
              children: <Widget>[
                const Spacer(),
                Text(
                  S.adhanScreenTitle,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.secondary,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  widget.prayerLabel,
                  style: theme.textTheme.displayMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.timeLabel,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                // سطر المعاينة بيظهر في المعاينة بس: وقت الأذان الحقيقي
                // الشاشة ما بتتكلمش عن نفسها.
                if (widget.playSound)
                  Text(
                    S.adhanPreviewNote,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _stop,
                    icon: const Icon(Icons.stop_rounded),
                    label: const Text(S.adhanScreenStop),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
