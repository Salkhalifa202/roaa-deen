import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import '../../core/brand.dart';
import 'tasbih_stats.dart';
import 'tasbih_texts.dart';

/// تقويم شهري ملوّن: كل يوم بلون على قدر ما سبّحت فيه، وشهر ورا شهر.
class TasbihCalendarScreen extends StatefulWidget {
  const TasbihCalendarScreen({super.key, this.now});

  final DateTime? now;

  @override
  State<TasbihCalendarScreen> createState() => _TasbihCalendarScreenState();
}

class _TasbihCalendarScreenState extends State<TasbihCalendarScreen> {
  late DateTime _month;

  DateTime get _now => widget.now ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    TasbihStats.ensureLoaded(_now);
    _month = DateTime(_now.year, _now.month);
  }

  void _shift(int months) {
    setState(() {
      _month = DateTime(_month.year, _month.month + months);
    });
  }

  bool get _canGoForward {
    final DateTime current = DateTime(_now.year, _now.month);
    return _month.isBefore(current);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color gold = isDark ? Brand.goldBright : Brand.goldDeep;

    final int daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final int firstWeekday = DateTime(_month.year, _month.month, 1).weekday;
    // الأسبوع يبدأ بالسبت: السبت = ٦ في DateTime.weekday.
    final int leading = (firstWeekday - DateTime.saturday) % 7;

    final List<int> counts = <int>[
      for (int day = 1; day <= daysInMonth; day++)
        TasbihStats.countOn(DateTime(_month.year, _month.month, day)),
    ];
    int monthTotal = 0;
    int activeDays = 0;
    int peak = 0;
    for (final int count in counts) {
      monthTotal += count;
      if (count > 0) activeDays++;
      if (count > peak) peak = count;
    }

    return Scaffold(
      appBar: AppBar(title: const Text(TasbihTexts.calendarTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
          children: <Widget>[
            Row(
              children: <Widget>[
                IconButton(
                  onPressed: () => _shift(-1),
                  icon: const Icon(Icons.chevron_right_rounded),
                  tooltip: TasbihTexts.previousMonth,
                ),
                Expanded(
                  child: Text(
                    '${TasbihTexts.monthName(_month.month)} ${arabicNumber(_month.year)}',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _canGoForward ? () => _shift(1) : null,
                  icon: const Icon(Icons.chevron_left_rounded),
                  tooltip: TasbihTexts.nextMonth,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: <Widget>[
                for (final String day in TasbihTexts.calendarWeekdays)
                  Expanded(
                    child: Center(
                      child: Text(
                        day,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 10.5,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: <Widget>[
                    for (int row = 0; row < ((leading + daysInMonth) / 7).ceil(); row++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: <Widget>[
                            for (int column = 0; column < 7; column++)
                              Expanded(
                                child: _DayCell(
                                  day: row * 7 + column - leading + 1,
                                  daysInMonth: daysInMonth,
                                  count: _countAt(counts, daysInMonth,
                                      row * 7 + column - leading + 1),
                                  peak: peak,
                                  gold: gold,
                                  isToday: _isToday(row * 7 + column - leading + 1),
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Expanded(
                  child: _Summary(
                    label: TasbihTexts.monthTotal,
                    value: arabicNumber(monthTotal),
                    gold: gold,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _Summary(
                    label: TasbihTexts.monthActiveDays,
                    value: arabicNumber(activeDays),
                    gold: gold,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _Summary(
                    label: TasbihTexts.monthPeak,
                    value: arabicNumber(peak),
                    gold: gold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  TasbihTexts.less,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 8),
                for (int level = 0; level < 4; level++)
                  Container(
                    width: 18,
                    height: 12,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: gold.withValues(alpha: <double>[0.10, 0.28, 0.52, 0.85][level]),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                const SizedBox(width: 8),
                Text(
                  TasbihTexts.more,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  int _countAt(List<int> counts, int daysInMonth, int day) {
    if (day < 1 || day > daysInMonth) return 0;
    return counts[day - 1];
  }

  bool _isToday(int day) {
    if (day < 1) return false;
    return _month.year == _now.year &&
        _month.month == _now.month &&
        day == _now.day;
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.daysInMonth,
    required this.count,
    required this.peak,
    required this.gold,
    required this.isToday,
  });

  final int day;
  final int daysInMonth;
  final int count;
  final int peak;
  final Color gold;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    if (day < 1 || day > daysInMonth) {
      return const SizedBox(height: 40);
    }
    final double ratio = peak == 0 ? 0 : count / peak;
    final double alpha = count == 0
        ? 0
        : (ratio <= 0.25
            ? 0.18
            : ratio <= 0.55
                ? 0.38
                : ratio <= 0.85
                    ? 0.62
                    : 0.88);

    return Container(
      height: 40,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: count == 0
            ? theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.06)
            : gold.withValues(alpha: alpha),
        borderRadius: BorderRadius.circular(10),
        border: isToday
            ? Border.all(color: gold, width: 1.4)
            : null,
      ),
      alignment: Alignment.center,
      child: Text(
        arabicNumber(day),
        style: theme.textTheme.labelMedium?.copyWith(
          fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
          color: alpha > 0.55
              ? (theme.brightness == Brightness.dark
                  ? const Color(0xFF1A1500)
                  : Colors.white)
              : theme.colorScheme.onSurface,
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.label,
    required this.value,
    required this.gold,
  });

  final String label;
  final String value;
  final Color gold;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: Column(
          children: <Widget>[
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w700,
                color: gold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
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
