import 'package:material_ui/material_ui.dart';

import '../../core/notifications.dart';
import '../../core/settings_controller.dart';
import '../../core/strings.dart';
import '../../theme/royal_ornament.dart';
import '../../widgets/row_chevron.dart';

/// بند واحد في قايمة التحقق.
class PrayerCheck {
  const PrayerCheck({
    required this.title,
    required this.detail,
    required this.ok,
    this.actionLabel,
    this.onAction,
    this.critical = true,
  });

  final String title;
  final String detail;
  final bool ok;
  final String? actionLabel;
  final Future<void> Function()? onAction;

  /// لو البند مش أساسي، فشله مش بيمنع الأذان من الشغل.
  final bool critical;
}

/// «التحقق من تذكيرات الصلاة»: قايمة بتتأكد إن كل اللي محتاجه الأذان شغال
/// فعلًا على الجهاز — الإشعارات، والمنبّه الدقيق، واستثناء البطارية، وصوت
/// التنبيه، والصلوات المفعّلة.
///
/// الفكرة إن أي مستخدم مش لاقي الأذان بيروح لصفحة واحدة يشوف فيها إيه الناقص
/// وزرار يصلحه، بدل ما يلف في إعدادات النظام.
class PrayerChecksScreen extends StatefulWidget {
  const PrayerChecksScreen({super.key, this.statusOverride});

  /// للاختبارات: الحالة اللي تتفرض بدل ما نسأل الجانب الأصلي.
  final NotificationStatus? statusOverride;

  @override
  State<PrayerChecksScreen> createState() => _PrayerChecksScreenState();
}

class _PrayerChecksScreenState extends State<PrayerChecksScreen> {
  NotificationStatus? _status;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    if (mounted) setState(() => _loading = true);
    final NotificationStatus status =
        widget.statusOverride ?? await NotificationBridge.status();
    if (!mounted) return;
    setState(() {
      _status = status;
      _loading = false;
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    await action();
    await _refresh();
  }

  List<PrayerCheck> _checks() {
    final SettingsController settings = SettingsController.instance;
    final NotificationStatus status =
        _status ?? const NotificationStatus();
    final bool android = status.supported;
    return <PrayerCheck>[
      PrayerCheck(
        title: S.checkNotifications,
        detail: android
            ? (status.notifications ? S.checkOk : S.checkNotificationsHint)
            : S.checkUnsupported,
        ok: android && status.notifications,
        actionLabel: android && !status.notifications ? S.checkAllow : null,
        onAction: () => _run(() async {
          await NotificationBridge.requestNotifications();
        }),
      ),
      PrayerCheck(
        title: S.checkExactAlarm,
        detail: status.exactAlarms ? S.checkOk : S.checkExactAlarmHint,
        ok: status.exactAlarms,
        actionLabel: status.exactAlarms ? null : S.checkOpen,
        onAction: () => _run(NotificationBridge.openExactAlarmSettings),
      ),
      PrayerCheck(
        title: S.checkBattery,
        detail: status.batteryUnrestricted ? S.checkOk : S.checkBatteryHint,
        ok: status.batteryUnrestricted,
        actionLabel: status.batteryUnrestricted ? null : S.checkAllow,
        onAction: () => _run(NotificationBridge.requestBatteryExemption),
        critical: false,
      ),
      PrayerCheck(
        title: S.checkAdhanOn,
        detail: settings.adhanEnabled ? S.checkOk : S.checkAdhanOnHint,
        ok: settings.adhanEnabled,
      ),
      PrayerCheck(
        title: S.checkSoundOn,
        detail: settings.adhanSound ? S.checkOk : S.checkSoundOnHint,
        ok: settings.adhanSound,
      ),
      PrayerCheck(
        title: S.checkPrayers,
        detail: settings.adhanPrayers.isEmpty
            ? S.checkPrayersHint
            : '${arabicCount(settings.adhanPrayers.length)} ${S.checkOfFive}',
        ok: settings.adhanPrayers.isNotEmpty,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color gold = RoyalPalette.goldFor(context);
    final List<PrayerCheck> checks = _checks();
    final int okCount = checks.where((PrayerCheck c) => c.ok).length;
    final bool allCritical = checks
        .where((PrayerCheck c) => c.critical)
        .every((PrayerCheck c) => c.ok);

    return RoyalSectionScaffold(
      title: S.checkTitle,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: <Widget>[
          RoyalCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  allCritical ? S.checkAllGood : S.checkNeedsWork,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: allCritical ? gold : theme.colorScheme.error,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${arabicCount(okCount)} ${S.checkOf} '
                  '${arabicCount(checks.length)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          for (final PrayerCheck check in checks)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: RoyalCard(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      check.ok
                          ? Icons.check_circle_rounded
                          : Icons.error_outline_rounded,
                      size: 20,
                      color: check.ok ? gold : theme.colorScheme.error,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            check.title,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            check.detail,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (check.actionLabel != null && check.onAction != null)
                      TextButton(
                        onPressed: () => check.onAction!(),
                        child: Text(check.actionLabel!),
                      ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              onPressed: _loading ? null : _refresh,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(S.checkAgain),
            ),
          ),
          if (_loading)
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// رقم عربي لعدد صغير — بيستخدم في عدّاد البنود.
String arabicCount(int value) {
  const List<String> digits = <String>[
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];
  final StringBuffer out = StringBuffer();
  for (final String ch in '$value'.split('')) {
    final int at = '0123456789'.indexOf(ch);
    out.write(at >= 0 ? digits[at] : ch);
  }
  return out.toString();
}

/// بطاقة مدخل الشاشة، تتستخدم في الإعدادات.
class PrayerChecksTile extends StatelessWidget {
  const PrayerChecksTile({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ListTile(
      leading: Icon(
        Icons.fact_check_outlined,
        color: theme.colorScheme.secondary,
      ),
      title: const Text(S.checkTitle),
      subtitle: Text(
        S.checkSubtitle,
        style: theme.textTheme.labelSmall?.copyWith(height: 1.6),
      ),
      trailing: const RowChevron(),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => const PrayerChecksScreen(),
        ),
      ),
    );
  }
}
