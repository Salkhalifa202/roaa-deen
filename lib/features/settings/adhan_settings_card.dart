import 'package:material_ui/material_ui.dart';

import '../../core/notifications.dart';
import '../../core/settings_controller.dart';
import '../../core/strings.dart';
import '../prayer/adhan_controller.dart';
import '../prayer/adhan_sounds.dart';
import '../prayer/prayer_service.dart';

/// قسم «الأذان والتنبيهات» في الإعدادات.
///
/// بيعرض حالة الإذونات الحقيقية على الجهاز (إشعارات، منبهات دقيقة،
/// استثناء البطارية) وبيقول للمستخدم يعمل إيه بالظبط لو حاجة ناقصة،
/// بدل ما يطلب الإذن من غير تفسير.
class AdhanSettingsCard extends StatefulWidget {
  const AdhanSettingsCard({super.key});

  @override
  State<AdhanSettingsCard> createState() => _AdhanSettingsCardState();
}

class _AdhanSettingsCardState extends State<AdhanSettingsCard>
    with WidgetsBindingObserver {
  NotificationStatus _status = const NotificationStatus();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _loadStatus();
  }

  Future<void> _loadStatus() async {
    final NotificationStatus status = await NotificationBridge.status();
    if (!mounted) return;
    setState(() {
      _status = status;
      _loading = false;
    });
  }

  Future<void> _afterChange() async {
    await AdhanController.sync();
    await _loadStatus();
  }

  Future<void> _explain(String reason, Future<void> Function() action) async {
    final bool? go = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(S.adhanStatusTitle),
        content: Text(reason, style: const TextStyle(height: 1.7)),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(S.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(S.adhanAllow),
          ),
        ],
      ),
    );
    if (go != true) return;
    await action();
    await _loadStatus();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final SettingsController settings = SettingsController.instance;

    return AnimatedBuilder(
      animation: settings,
      builder: (BuildContext context, Widget? _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Card(
              child: Column(
                children: <Widget>[
                  SwitchListTile(
                    title: Text(
                      S.adhanTitle,
                      style: textTheme.bodyLarge
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(S.adhanSubtitle),
                    value: settings.adhanEnabled,
                    onChanged: (bool value) async {
                      await settings.setAdhanEnabled(value);
                      await _afterChange();
                    },
                  ),
                  if (settings.adhanEnabled) ...<Widget>[
                    Divider(height: 1, color: theme.dividerColor),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          S.adhanPerPrayer,
                          style: textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 6, 10, 12),
                      child: Row(
                        children: <Widget>[
                          for (final String key in SettingsController.prayerKeys)
                            Expanded(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 2),
                                child: FilterChip(
                                  label: Text(
                                    PrayerService.nameOf(key),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: textTheme.labelMedium,
                                  ),
                                  labelPadding: EdgeInsets.zero,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 8,
                                  ),
                                  visualDensity: VisualDensity.compact,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  selected: settings.adhanPrayers.contains(key),
                                  showCheckmark: false,
                                  onSelected: (bool selected) async {
                                    await settings.setAdhanPrayer(key, selected);
                                    await _afterChange();
                                  },
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (settings.adhanPrayers.isEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: Text(
                          S.adhanNoneSelected,
                          style: textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ),
                    Divider(height: 1, color: theme.dividerColor),
                    SwitchListTile(
                      title: Text(S.adhanSoundTitle),
                      subtitle: const Text(S.adhanSoundSubtitle),
                      value: settings.adhanSound,
                      onChanged: (bool value) async {
                        await settings.setAdhanSound(value);
                        await _afterChange();
                      },
                    ),
                    if (settings.adhanSound && adhanSounds.length > 1) ...<Widget>[
                      Divider(height: 1, color: theme.dividerColor),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            S.adhanSoundPick,
                            style: textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                      for (final AdhanSound sound in adhanSounds)
                        ListTile(
                          dense: true,
                          selected: settings.adhanSoundId == sound.id,
                          leading: Icon(
                            settings.adhanSoundId == sound.id
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: settings.adhanSoundId == sound.id
                                ? theme.colorScheme.secondary
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                          title: Text(sound.name),
                          subtitle: Text(
                            sound.isDeviceTone
                                ? S.adhanSoundDeviceNote
                                : '${sound.licence ?? ''} · ${sound.credit ?? ''}',
                            style: textTheme.labelSmall,
                          ),
                          trailing: sound.isDeviceTone
                              ? null
                              : IconButton(
                                  tooltip: S.adhanSoundPreview,
                                  onPressed: () => NotificationBridge.previewSound(
                                    sound.asset,
                                  ),
                                  icon: const Icon(
                                    Icons.play_circle_outline_rounded,
                                  ),
                                ),
                          onTap: () async {
                            await settings.setAdhanSoundId(sound.id);
                            await _afterChange();
                          },
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: Text(
                          S.adhanSoundFullNote,
                          style: textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.7,
                          ),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        S.adhanStatusTitle,
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    )
                  else if (!_status.supported)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      child: Text(
                        S.adhanUnsupported,
                        style: textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  else ...<Widget>[
                    _StatusRow(
                      ok: _status.notifications,
                      label: S.adhanPermNotifications,
                      why: S.adhanWhyNotifications,
                      actionLabel: S.adhanAllow,
                      onAction: () => _explain(
                        S.adhanWhyNotifications,
                        NotificationBridge.requestNotifications,
                      ),
                    ),
                    _StatusRow(
                      ok: _status.exactAlarms,
                      label: S.adhanPermExact,
                      why: S.adhanWhyExact,
                      actionLabel: S.adhanAllow,
                      onAction: () => _explain(
                        S.adhanWhyExact,
                        NotificationBridge.openExactAlarmSettings,
                      ),
                    ),
                    _StatusRow(
                      ok: _status.batteryUnrestricted,
                      label: S.adhanPermBattery,
                      why: S.adhanWhyBattery,
                      actionLabel: S.adhanAllow,
                      onAction: () => _explain(
                        S.adhanWhyBattery,
                        NotificationBridge.requestBatteryExemption,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                      child: Text(
                        '${S.adhanDeviceNote}\n\n${S.adhanScheduleNote}',
                        style: textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.7,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: SwitchListTile(
                title: Text(S.adhanCountdownTitle),
                subtitle: const Text(S.adhanCountdownSubtitle),
                value: settings.countdownEnabled,
                onChanged: (bool value) async {
                  await settings.setCountdownEnabled(value);
                  await _afterChange();
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.ok,
    required this.label,
    required this.why,
    required this.actionLabel,
    required this.onAction,
  });

  final bool ok;
  final String label;
  final String why;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    return ListTile(
      dense: true,
      leading: Icon(
        ok ? Icons.check_circle_rounded : Icons.error_outline_rounded,
        color: ok ? theme.colorScheme.secondary : theme.colorScheme.error,
        size: 20,
      ),
      title: Text(label, style: textTheme.bodyMedium),
      subtitle: ok ? null : Text(why, style: textTheme.labelSmall),
      trailing: ok
          ? Text(
              S.adhanGranted,
              style: textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.secondary,
              ),
            )
          : TextButton(onPressed: onAction, child: Text(actionLabel)),
    );
  }
}
