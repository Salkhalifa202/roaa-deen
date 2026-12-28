import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/settings_controller.dart';
import '../../core/strings.dart';
import '../settings/settings_screen.dart';
import 'prayer_methods.dart';
import 'prayer_service.dart';

/// شاشة مواقيت الصلاة: الموقع، الطريقة، ومواقيت اليوم.
class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key, this.now});

  /// وقت ثابت يُمرَّر في الاختبارات عشان الصور ما تتغيّرش مع الساعة.
  final DateTime? now;

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  PrayerLocation _location = PrayerService.savedOrDefault();
  bool _locating = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
    if (!SettingsController.instance.hasLocation) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (_locating) return;
    setState(() => _locating = true);
    final location = await PrayerService.locate();
    if (!mounted) return;
    setState(() {
      _location = location;
      _locating = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final settings = SettingsController.instance;
    final now = widget.now ?? DateTime.now();
    final day = PrayerService.dayFor(
      location: _location,
      methodKey: settings.methodKey,
      hanafi: settings.hanafi,
    );
    final next = PrayerService.next(
      location: _location,
      methodKey: settings.methodKey,
      hanafi: settings.hanafi,
      now: now,
    );
    final method = prayerMethodByKey(settings.methodKey);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                S.prayerTitle,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: S.refresh,
                onPressed: _locating ? null : _refresh,
                icon: _locating
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location_rounded),
              ),
            ],
          ),
          Text(
            formatDateArabic(now),
            style: textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.place_outlined,
                    size: 18,
                    color: theme.colorScheme.secondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          _location.label,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          _location.coords,
                          style: textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_locating)
                    Text(
                      S.locating,
                      style: textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (_location.isFallback) ...<Widget>[
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Icon(
                  Icons.info_outline_rounded,
                  size: 15,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    S.locationDenied,
                    style: textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 18),
          Card(
            child: Column(
              children: <Widget>[
                for (var i = 0; i < day.slots.length; i++) ...<Widget>[
                  _PrayerTile(
                    name: day.slots[i].name,
                    time: formatClock(day.slots[i].time),
                    isNext: next.slot.time == day.slots[i].time,
                    remaining: next.slot.time == day.slots[i].time
                        ? formatRemaining(next.remaining)
                        : null,
                  ),
                  // الشروق نهاية وقت الفجر، فمكانه بعد الفجر مباشرة.
                  if (i == 0)
                    _PrayerTile(
                      name: S.sunrise,
                      time: formatClock(day.sunrise),
                      muted: true,
                    ),
                ],
                const SizedBox(height: 8),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.calculate_outlined,
                color: theme.colorScheme.secondary,
              ),
              title: Text(
                method.label,
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                settings.hanafi ? '${S.asrMadhab}: ${S.madhabHanafi}' : S.method,
                style: textTheme.labelSmall,
              ),
              trailing: const Icon(Icons.chevron_left_rounded),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'المواقيت محسوبة فلكيًا بالموقع الحالي. لو لاحظت فرقًا عن مسجدك، '
            'تقدر تغيّر طريقة الحساب من الإعدادات.',
            style: textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _PrayerTile extends StatelessWidget {
  const _PrayerTile({
    required this.name,
    required this.time,
    this.isNext = false,
    this.remaining,
    this.muted = false,
  });

  final String name;
  final String time;
  final bool isNext;
  final String? remaining;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isNext
            ? theme.colorScheme.secondary.withValues(alpha: 0.10)
            : null,
        border: Border(
          bottom: BorderSide(color: theme.dividerColor, width: 0.6),
        ),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 4,
            height: 22,
            decoration: BoxDecoration(
              color: isNext
                  ? theme.colorScheme.secondary
                  : muted
                      ? Colors.transparent
                      : theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            name,
            style: textTheme.bodyLarge?.copyWith(
              fontWeight: isNext ? FontWeight.w700 : FontWeight.w500,
              color: muted ? theme.colorScheme.onSurfaceVariant : null,
            ),
          ),
          if (remaining != null) ...<Widget>[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondary.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$remaining',
                style: textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.secondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          const Spacer(),
          Text(
            time,
            style: textTheme.bodyLarge?.copyWith(
              fontWeight: isNext ? FontWeight.w700 : FontWeight.w500,
              color: isNext
                  ? theme.colorScheme.secondary
                  : muted
                      ? theme.colorScheme.onSurfaceVariant
                      : null,
            ),
          ),
        ],
      ),
    );
  }
}
