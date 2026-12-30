import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import '../../core/brand.dart';
import '../../core/tasbih_state.dart';
import 'tasbih_calendar_screen.dart';
import 'tasbih_stats.dart';
import 'tasbih_texts.dart';

/// إحصائيات المسبحة: عدد اليوم، والإجمالي، وسلسلة الأيام المتتابعة،
/// ورسم لآخر سبعة أيام.
class TasbihStatsScreen extends StatefulWidget {
  const TasbihStatsScreen({super.key, this.now});

  final DateTime? now;

  @override
  State<TasbihStatsScreen> createState() => _TasbihStatsScreenState();
}

class _TasbihStatsScreenState extends State<TasbihStatsScreen> {
  DateTime get _now => widget.now ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    TasbihStats.ensureLoaded(_now);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color gold = isDark ? Brand.goldBright : Brand.goldDeep;
    final List<({DateTime date, int count})> week =
        TasbihStats.lastDays(_now, 7);

    return Scaffold(
      appBar: AppBar(title: const Text(TasbihTexts.statsTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: <Widget>[
            _TodayCard(now: _now, gold: gold),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: _MiniCard(
                    label: TasbihTexts.total,
                    value: TasbihStats.total,
                    icon: Icons.functions_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MiniCard(
                    label: TasbihTexts.streak,
                    value: TasbihStats.streak,
                    icon: Icons.local_fire_department_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MiniCard(
                    label: TasbihTexts.bestStreak,
                    value: TasbihStats.best,
                    icon: Icons.emoji_events_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(Icons.bar_chart_rounded, size: 16, color: gold),
                        const SizedBox(width: 6),
                        Text(
                          TasbihTexts.lastSeven,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: gold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _WeekChart(days: week, gold: gold),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => TasbihCalendarScreen(now: widget.now),
                ),
              ),
              icon: const Icon(Icons.calendar_month_rounded, size: 18),
              label: const Text(TasbihTexts.calendarLink),
            ),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Expanded(
                  child: _PlainCard(
                    label: TasbihTexts.bestDay,
                    value: arabicNumber(TasbihStats.bestDay),
                    icon: Icons.workspace_premium_rounded,
                    gold: gold,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _PlainCard(
                    label: TasbihTexts.activeDays,
                    value: arabicNumber(TasbihStats.activeDays),
                    icon: Icons.event_available_rounded,
                    gold: gold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                TasbihTexts.streakNote,
                style: theme.textTheme.bodySmall?.copyWith(
                  height: 1.8,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.now, required this.gold});

  final DateTime now;
  final Color gold;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final int target = TasbihState.target.value;

    return ValueListenableBuilder<int>(
      valueListenable: TasbihStats.today,
      builder: (BuildContext context, int today, _) {
        final double progress = target > 0 ? math.min(1, today / target) : 0;
        return Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(Icons.today_rounded, size: 16, color: gold),
                    const SizedBox(width: 6),
                    Text(
                      TasbihTexts.today,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: gold,
                      ),
                    ),
                    const Spacer(),
                    ValueListenableBuilder<int>(
                      valueListenable: TasbihStats.streak,
                      builder: (BuildContext context, int streak, _) =>
                          streak == 0
                              ? const SizedBox.shrink()
                              : Row(
                                  children: <Widget>[
                                    Icon(Icons.local_fire_department_rounded,
                                        size: 14, color: gold),
                                    const SizedBox(width: 4),
                                    Text(
                                      TasbihTexts.dayCount(streak),
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(color: gold),
                                    ),
                                  ],
                                ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      arabicNumber(today),
                      style: theme.textTheme.displayMedium?.copyWith(
                        fontFamily: 'Cairo',
                        fontSize: 56,
                        height: 1.1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        '${TasbihTexts.todayGoal} · ${arabicNumber(target)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor:
                        theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.20),
                    valueColor: AlwaysStoppedAnimation<Color>(gold),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MiniCard extends StatelessWidget {
  const _MiniCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final ValueNotifier<int> value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color gold = isDark ? Brand.goldBright : Brand.goldDeep;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        child: Column(
          children: <Widget>[
            Icon(icon, size: 17, color: gold),
            const SizedBox(height: 8),
            ValueListenableBuilder<int>(
              valueListenable: value,
              builder: (BuildContext context, int v, _) => Text(
                arabicNumber(v),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10.5,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// كارت بسيط: أيقونة، رقم، ووصف.
class _PlainCard extends StatelessWidget {
  const _PlainCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.gold,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color gold;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 16, color: gold),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w700,
                color: gold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// سبعة أعمدة، عمود لكل يوم، بارتفاع نسبي لأعلى عدد في الأسبوع.
class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.days, required this.gold});

  final List<({DateTime date, int count})> days;
  final Color gold;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    int peak = 0;
    for (final ({DateTime date, int count}) day in days) {
      peak = math.max(peak, day.count);
    }
    if (peak == 0) peak = 1;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        for (final ({DateTime date, int count}) day in days)
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  arabicNumber(day.count),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 6 + 74 * (day.count / peak),
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        gold,
                        gold.withValues(alpha: 0.35),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  arabicNumber(day.date.day),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
