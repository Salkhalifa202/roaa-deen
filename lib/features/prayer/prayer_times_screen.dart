import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/brand.dart';
import '../../theme/royal_ornament.dart';
import '../../core/capture.dart';
import '../../core/arabic_digits.dart';
import '../../core/settings_controller.dart';
import '../../core/share_card_layer.dart';
import '../../core/strings.dart';
import '../settings/settings_screen.dart';
import 'adhan_controller.dart';
import 'last_third.dart';
import 'prayer_methods.dart';
import 'prayer_share_card.dart';
import 'prayer_service.dart';
import '../../widgets/row_chevron.dart';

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
  final GlobalKey _cardKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
    // مفيش تحديد موقع تلقائي: الشاشة كانت بتحلّ موقع من نفسها بعد أول فريم
    // وتبدّل اللي بتحسب منه، فطلعت مواقيت مختلفة عن شريط الرئيسية لنفس اليوم.
    // الموقع بيتحدّث بضغطة المستخدم بس، وكل الشاشات بتقرأ المخزَّن.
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

  /// بيصوّر كارت الصلاة من نفس الشجرة (1080×1350) وبيشاركه.
  Future<void> _shareCard() async {
    final DateTime now = widget.now ?? DateTime.now();
    final SettingsController settings = SettingsController.instance;
    final NextPrayer next = PrayerService.next(
      location: _location,
      methodKey: settings.methodKey,
      hanafi: settings.hanafi,
      now: now,
    );
    final Uint8List bytes = await captureWidget(_cardKey);
    final Directory dir = await getTemporaryDirectory();
    final File file = File('${dir.path}/roaa_prayer_${next.slot.key}.png');
    await file.writeAsBytes(bytes);
    await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[XFile(file.path)],
        text: '${S.prayerCardNext}: ${next.slot.name} · ${Brand.appNameAr}',
      ),
    );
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
      date: now,
    );
    final next = PrayerService.next(
      location: _location,
      methodKey: settings.methodKey,
      hanafi: settings.hanafi,
      now: now,
    );
    final method = prayerMethodByKey(settings.methodKey);
    final PrayerDay tomorrow = PrayerService.dayFor(
      location: _location,
      methodKey: settings.methodKey,
      hanafi: settings.hanafi,
      date: DateTime(now.year, now.month, now.day + 1),
    );
    DateTime? maghribToday;
    for (final PrayerSlot slot in day.slots) {
      if (slot.key == 'maghrib') maghribToday = slot.time;
    }
    DateTime? fajrTomorrow;
    for (final PrayerSlot slot in tomorrow.slots) {
      if (slot.key == 'fajr') fajrTomorrow = slot.time;
    }
    final DateTime? lastThird = maghribToday == null || fajrTomorrow == null
        ? null
        : lastThirdStart(maghrib: maghribToday, fajr: fajrTomorrow);

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Positioned.fill(
          child: SafeArea(
            child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: <Widget>[
          Row(
            children: <Widget>[
              const Spacer(),
              IconButton(
                tooltip: S.sharePrayerCard,
                onPressed: _shareCard,
                icon: const Icon(Icons.ios_share_rounded),
              ),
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
          const SizedBox(height: 8),
          // فاصل ذهبي بين المواقيت وأوقات القيام: نفس فاصل الفهرس.
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: RoyalRule(height: 14),
          ),
          const SizedBox(height: 8),
          if (lastThird != null) ...<Widget>[
            Card(
              child: Column(
                children: <Widget>[
                  ListTile(
                    leading: Icon(
                      Icons.nightlight_round,
                      color: theme.colorScheme.secondary,
                    ),
                    title: Text(
                      S.qiyamTitle,
                      style: textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '${formatClock(lastThird)} · ${S.qiyamMethod}',
                      style: textTheme.labelSmall?.copyWith(
                        fontFamily: 'Amiri',
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ),
                  SwitchListTile(
                    value: settings.qiyamAlarmEnabled,
                    onChanged: (bool value) async {
                      await settings.setQiyamAlarmEnabled(value);
                      await AdhanController.sync();
                      if (mounted) setState(() {});
                    },
                    title: Text(S.qiyamAlarm, style: textTheme.bodyMedium),
                    subtitle: Text(
                      S.qiyamAlarmHint,
                      style: textTheme.labelSmall?.copyWith(height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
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
              trailing: const RowChevron(),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
              ),
            ),
          ),
          _OffsetsCard(onChanged: () => setState(() {})),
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
          ),
        ),
        ShareCardLayer(
          boundaryKey: _cardKey,
          child: PrayerShareCard(
            prayerName: next.slot.name,
            prayerTime: formatClock(next.slot.time),
            hijriDate: hijriLabel(now),
            cityName: _location.label,
          ),
        ),
      ],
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
                  fontFamily: 'Amiri',
                  fontSize: 12,
                  color: theme.colorScheme.secondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          const Spacer(),
          Text(
            time,
            // الأرقام العربية في مقاس كبير: «٥» و«٠» بيتلخبطوا في مقاس صغير.
            style: textTheme.titleMedium?.copyWith(
              fontFamily: 'Amiri',
              fontSize: 24,
              fontWeight: isNext ? FontWeight.w700 : FontWeight.w400,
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

/// تعديل دقائق كل صلاة لمطابقة مسجد المستخدم.
class _OffsetsCard extends StatelessWidget {
  const _OffsetsCard({this.onChanged});

  final VoidCallback? onChanged;

  Future<void> _apply(String key, int minutes) async {
    await SettingsController.instance.setOffset(key, minutes);
    await AdhanController.sync();
    onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final settings = SettingsController.instance;
    return AnimatedBuilder(
      animation: settings,
      builder: (BuildContext context, Widget? _) {
        final bool any = SettingsController.prayerKeys
            .any((String key) => settings.offsetFor(key) != 0);
        return Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.tune_rounded,
                      size: 18,
                      color: theme.colorScheme.secondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      S.offsetsTitle,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    if (any)
                      TextButton(
                        onPressed: () async {
                          for (final String key in SettingsController.prayerKeys) {
                            await settings.setOffset(key, 0);
                          }
                          await AdhanController.sync();
                          onChanged?.call();
                        },
                        child: const Text(S.offsetsReset),
                      ),
                  ],
                ),
                Text(
                  S.offsetsHint,
                  style: textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 6),
                for (final String key in SettingsController.prayerKeys)
                  _OffsetRow(
                    name: PrayerService.nameOf(key),
                    minutes: settings.offsetFor(key),
                    onDelta: (int delta) =>
                        _apply(key, settings.offsetFor(key) + delta),
                  ),
                const SizedBox(height: 4),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OffsetRow extends StatelessWidget {
  const _OffsetRow({
    required this.name,
    required this.minutes,
    required this.onDelta,
  });

  final String name;
  final int minutes;
  final ValueChanged<int> onDelta;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final bool adjusted = minutes != 0;
    return Row(
      children: <Widget>[
        SizedBox(
          width: 56,
          child: Text(
            name,
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: adjusted ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
        const Spacer(),
        IconButton(
          visualDensity: VisualDensity.compact,
          onPressed: minutes <= -SettingsController.maxOffset
              ? null
              : () => onDelta(-1),
          icon: const Icon(Icons.remove_circle_outline_rounded),
          tooltip: '-',
        ),
        SizedBox(
          width: 58,
          child: Text(
            adjusted
                ? (minutes > 0 ? '+${arabicNumber(minutes)}' : arabicNumber(minutes))
                : arabicNumber(0),
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: adjusted
                  ? theme.colorScheme.secondary
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          onPressed:
              minutes >= SettingsController.maxOffset ? null : () => onDelta(1),
          icon: const Icon(Icons.add_circle_outline_rounded),
          tooltip: '+',
        ),
      ],
    );
  }
}
