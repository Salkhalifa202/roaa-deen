import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import '../../theme/app_theme.dart';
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
                      // «٠/٨»: الصفر العربي نقطة، فبيكبر شوية عشان ما يتقريش شرطة.
                      style: textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.secondary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // شبكة منتظمة ٤×٢ بدل الالتفاف الحر: الشرائح كانت بتطلع
                // ٤ ثم ٣ ثم ١ بفراغ غير متساوٍ.
                GridView.count(
                  crossAxisCount: 4,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 2.05,
                  children: <Widget>[
                    for (final String item in WorshipLog.all)
                      _WorshipTile(
                        label: _label(item),
                        // الخمس صلوات بأميري زي الكارت؛ الأذكار والورد
                        // بيفضلوا على خط الواجهة.
                        prayer: _isPrayer(item),
                        done: done.contains(item),
                        onTap: () => WorshipLog.toggle(item, _now),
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

  bool _isPrayer(String item) =>
      const <String>{'fajr', 'dhuhr', 'asr', 'maghrib', 'isha'}.contains(item);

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

/// شريحة واحدة في شبكة سجل العبادات.
class _WorshipTile extends StatelessWidget {
  const _WorshipTile({
    required this.label,
    required this.prayer,
    required this.done,
    required this.onTap,
  });

  final String label;
  final bool prayer;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color gold = theme.colorScheme.secondary;
    return Material(
      color: done ? const Color(0xFF0E3B3A) : theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: done ? gold : gold.withValues(alpha: 0.34),
          width: 0.9,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontFamily: prayer ? AppTheme.textFont : null,
                  fontWeight: FontWeight.w600,
                  color: done ? const Color(0xFFE0C158) : theme.colorScheme.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
