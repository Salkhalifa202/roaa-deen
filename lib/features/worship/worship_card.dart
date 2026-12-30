import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import '../../core/strings.dart';
import 'worship_log.dart';

/// كارت سجل العبادات في الرئيسية: صفوف تتبعت بضغطة، وعدّاد للي اتعمل.
class WorshipCard extends StatefulWidget {
  const WorshipCard({super.key, this.now});

  final DateTime? now;

  @override
  State<WorshipCard> createState() => _WorshipCardState();
}

class _WorshipCardState extends State<WorshipCard> {
  DateTime get _now => widget.now ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    WorshipLog.load(_now);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    return ValueListenableBuilder<Set<String>>(
      valueListenable: WorshipLog.today,
      builder: (BuildContext context, Set<String> done, Widget? child) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.checklist_rounded,
                      size: 18,
                      color: theme.colorScheme.secondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      S.worshipTitle,
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${arabicNumber(WorshipLog.doneCount(done))}/'
                      '${arabicNumber(WorshipLog.total)}',
                      style: textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final String item in WorshipLog.all)
                      FilterChip(
                        label: Text(_label(item)),
                        selected: done.contains(item),
                        onSelected: (bool _) => WorshipLog.toggle(item, _now),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: WorshipLog.total == 0
                      ? 0
                      : WorshipLog.doneCount(done) / WorshipLog.total,
                  minHeight: 5,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    theme.colorScheme.secondary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _label(String item) {
    switch (item) {
      case 'fajr':
        return S.fajr;
      case 'dhuhr':
        return S.dhuhr;
      case 'asr':
        return S.asr;
      case 'maghrib':
        return S.maghrib;
      case 'isha':
        return S.isha;
      case WorshipLog.morningAdhkar:
        return S.worshipMorning;
      case WorshipLog.eveningAdhkar:
        return S.worshipEvening;
      case WorshipLog.quranWird:
        return S.worshipQuran;
    }
    return item;
  }
}
