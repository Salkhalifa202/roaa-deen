import 'package:hijri/hijri_calendar.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import '../../core/strings.dart';
import '../../theme/royal_ornament.dart';
import '../prayer/prayer_service.dart';

/// تقويم هجري وميلادي، مع أيام الصيام المستحبة القادمة.
///
/// الحساب بتقويم أم القرى (نفس حساب التاريخ في كارت الصلاة)، والتواريخ
/// تقديرية: بداية الشهر بتتحدد بالرؤية، وده مكتوب على الشاشة.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, this.now});

  final DateTime? now;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late final DateTime _today;

  @override
  void initState() {
    super.initState();
    final DateTime now = widget.now ?? DateTime.now();
    _today = DateTime(now.year, now.month, now.day);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final List<_FastDay> upcoming = _upcomingFasts(_today);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: <Widget>[
        Text(
          S.calendarSubtitle,
          style: textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.7,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  S.calendarToday,
                  style: textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  hijriLabel(_today),
                  // Amiri: أرقام التاريخ الهجري في نفس شكل باقي أرقام التطبيق.
                  style: textTheme.titleLarge?.copyWith(
                    fontFamily: 'Amiri',
                    fontWeight: FontWeight.w700,
                    height: 1.6,
                  ),
                ),
                Text(
                  _gregorian(_today),
                  style: textTheme.bodyMedium?.copyWith(
                    fontFamily: 'Amiri',
                    fontSize: 15,
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        // فاصل ذهبي بين تاريخ النهارده وقائمة الصيام.
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: RoyalRule(height: 12),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  S.calendarFasting,
                  style: textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                if (upcoming.isEmpty)
                  Text(
                    S.calendarNoFasting,
                    style: textTheme.bodyMedium,
                  ),
                for (final _FastDay day in upcoming)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(
                          Icons.nightlight_round,
                          size: 16,
                          color: theme.colorScheme.secondary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                day.reason,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${_gregorian(day.date)} · ${hijriLabel(day.date)}',
                                style: textTheme.labelSmall?.copyWith(
                                  fontFamily: 'Amiri',
                                  fontSize: 13,
                                  color: theme.colorScheme.onSurfaceVariant,
                                  height: 1.6,
                                ),
                              ),
                              if (day.reminderNight != null)
                                Text(
                                  '${S.calendarReminderNight}: '
                                  '${_gregorian(day.reminderNight!)}',
                                  style: textTheme.labelSmall?.copyWith(
                                    fontFamily: 'Amiri',
                                    fontSize: 13,
                                    color: theme.colorScheme.secondary,
                                    height: 1.6,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  S.calendarNote,
                  style: textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.7,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<_FastDay> _upcomingFasts(DateTime today) {
    final List<_FastDay> out = <_FastDay>[];
    for (int i = 0; i < 40 && out.length < 6; i++) {
      final DateTime day = today.add(Duration(days: i));
      final HijriCalendar h = HijriCalendar.fromDate(day);
      final int weekday = day.weekday; // ١ = الاثنين … ٧ = الأحد
      if (weekday == DateTime.monday || weekday == DateTime.thursday) {
        out.add(
          _FastDay(
            date: day,
            reason: weekday == DateTime.monday
                ? S.calendarMonday
                : S.calendarThursday,
            reminderNight: day.subtract(const Duration(days: 1)),
          ),
        );
      } else if (h.hDay == 13 || h.hDay == 14 || h.hDay == 15) {
        out.add(
          _FastDay(
            date: day,
            reason: S.calendarWhiteDays,
            reminderNight: day.subtract(const Duration(days: 1)),
          ),
        );
      }
    }
    return out;
  }

  String _gregorian(DateTime d) {
    const List<String> months = <String>[
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    return '${arabicNumber(d.day)} ${months[d.month - 1]} '
        '${arabicNumber(d.year)}';
  }
}

class _FastDay {
  const _FastDay({
    required this.date,
    required this.reason,
    required this.reminderNight,
  });

  final DateTime date;
  final String reason;
  final DateTime? reminderNight;
}
