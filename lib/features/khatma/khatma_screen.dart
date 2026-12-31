import 'package:material_ui/material_ui.dart';

import '../../core/strings.dart';
import 'khatm_dua_screen.dart';
import 'khatma_state.dart';
import '../../theme/royal_ornament.dart';
import '../../core/arabic_digits.dart';

/// شاشة ختمة القرآن: المستخدم بيحدد المدة، والتطبيق بيحسب الورد اليومي
/// بالصفحات، وبيتابع اللي اتقرأ.
class KhatmaScreen extends StatefulWidget {
  const KhatmaScreen({super.key, this.now});

  /// وقت ثابت يُمرَّر في الاختبارات.
  final DateTime? now;

  @override
  State<KhatmaScreen> createState() => _KhatmaScreenState();
}

class _KhatmaScreenState extends State<KhatmaScreen> {
  DateTime get _now => widget.now ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    KhatmaState.load();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    return ValueListenableBuilder<int>(
      valueListenable: KhatmaState.read,
      builder: (BuildContext context, int read, Widget? child) {
        return ValueListenableBuilder<int>(
          valueListenable: KhatmaState.days,
          builder: (BuildContext context, int days, Widget? child) {
            return ValueListenableBuilder<DateTime?>(
              valueListenable: KhatmaState.start,
              builder: (BuildContext context, DateTime? start, Widget? child) {
                final bool started = start != null;
                final int perDay = KhatmaState.pagesPerDay(days);
                final int from = KhatmaState.todayFrom(read);
                final int to = KhatmaState.todayTo(read);
                final int dayNumber = KhatmaState.dayNumber(_now);
                final DateTime? finish = KhatmaState.expectedFinish();
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                  children: <Widget>[
                    Text(
                      S.khatmaSubtitle,
                      style: textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.7,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _planCard(
                      context,
                      days: days,
                      read: read,
                      started: started,
                      perDay: perDay,
                      from: from,
                      to: to,
                      dayNumber: dayNumber,
                      finish: finish,
                    ),
                    const SizedBox(height: 8),
                    // فاصل ذهبي بين خطة الختمة ومدتها.
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: RoyalRule(height: 12),
                    ),
                    const SizedBox(height: 8),
                    _durationCard(context, days: days, started: started),
                    const SizedBox(height: 18),
                    // دعاء الختم: صفحة مستقلة، لأن نصها ودرجته محتاجين
                    // مساحة وشرح، مش سطر جوه كارت.
                    Card(
                      child: ListTile(
                        leading: Icon(
                          Icons.volunteer_activism_rounded,
                          color: theme.colorScheme.secondary,
                        ),
                        title: const Text(S.khatmDuaOpen),
                        subtitle: const Text('الثابت بسنده، وصيغة مقترحة بدرجتها'),
                        trailing: const Icon(Icons.chevron_left_rounded),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (BuildContext context) =>
                                const KhatmDuaScreen(),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _planCard(
    BuildContext context, {
    required int days,
    required int read,
    required bool started,
    required int perDay,
    required int from,
    required int to,
    required int dayNumber,
    required DateTime? finish,
  }) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.auto_stories_rounded,
                  size: 18,
                  color: theme.colorScheme.secondary,
                ),
                const SizedBox(width: 8),
                Text(
                  S.khatmaPerDay,
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  '${arabicNumber(perDay)} ${S.khatmaPage}',
                  style: textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: KhatmaState.progress(read),
              minHeight: 6,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(
                theme.colorScheme.secondary,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              started
                  ? '${S.khatmaToday}: ${arabicNumber(from)} – ${arabicNumber(to)}'
                      ' · ${S.khatmaDay} ${arabicNumber(dayNumber)}'
                  : '${S.khatmaToday}: ${arabicNumber(from)} – '
                      '${arabicNumber(to)}',
              style: textTheme.bodyMedium?.copyWith(height: 1.6),
            ),
            if (finish != null) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                '${S.khatmaFinish}: ${_date(finish)}',
                style: textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Expanded(
                  child: FilledButton(
                    onPressed: read >= KhatmaState.totalPages
                        ? null
                        : () async {
                            if (!started) await KhatmaState.startPlan(_now);
                            final int next = read + perDay;
                            await KhatmaState.setRead(next);
                          },
                    child: Text(S.khatmaDone),
                  ),
                ),
                const SizedBox(width: 10),
                if (started)
                  TextButton(
                    onPressed: () => KhatmaState.reset(),
                    child: Text(S.khatmaReset),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _durationCard(
    BuildContext context, {
    required int days,
    required bool started,
  }) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              S.khatmaPlanDays,
              style: textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.secondary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final int preset in KhatmaState.presets)
                  ChoiceChip(
                    label: Text(arabicNumber(preset)),
                    selected: days == preset,
                    onSelected: (bool _) => KhatmaState.setDays(preset),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                TextButton.icon(
                  onPressed: days > 1
                      ? () => KhatmaState.setDays(days - 1)
                      : null,
                  icon: const Icon(Icons.remove_rounded, size: 18),
                  label: const Text('١'),
                ),
                Expanded(
                  child: Text(
                    '${arabicNumber(days)} ${S.khatmaDay} · '
  '${arabicNumber(KhatmaState.pagesPerDay(days))} ${S.khatmaPage} في اليوم',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(height: 1.6),
                  ),
                ),
                TextButton.icon(
                  onPressed: days < KhatmaState.totalPages
                      ? () => KhatmaState.setDays(days + 1)
                      : null,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('١'),
                ),
              ],
            ),
            if (!started) ...<Widget>[
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: () => KhatmaState.startPlan(_now),
                child: Text(S.khatmaStart),
              ),
            ],
            const SizedBox(height: 10),
            Text(
              'تُحسب الخطة على ٦٠٤ صفحات، والورد بالصفحات لا بالسور، لتتمكن '
              'من المتابعة من أي نسخة مصحف بالترقيم نفسه.',
              style: textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _date(DateTime d) =>
      '${d.day}/${d.month}/${d.year}';
}
