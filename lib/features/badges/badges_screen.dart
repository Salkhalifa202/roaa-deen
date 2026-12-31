// Badge اسم ويدجت في Material، وده اسم الموديل بتاعنا: بنخفي ويدجت Material.
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../core/arabic_digits.dart';
import '../../core/storage.dart';
import '../../core/strings.dart';
import '../../theme/royal_ornament.dart';
import '../worship/worship_log.dart';
import 'badges.dart';

/// شاشة الأوسمة: أوسمة هادئة، تُحسب من سجل العبادات والختمة وقت الفتح.
///
/// ما فيش صوت، ولا إشعار، ولا «٣ من ٧»: إما تحقّق الوسم أو باقي شرطه
/// مكتوب بالكلام.
class BadgesScreen extends StatelessWidget {
  const BadgesScreen({super.key, this.days, this.pagesRead});

  /// للاختبار: سجل جاهز بدل التخزين.
  final Map<DateTime, Set<String>>? days;
  final int? pagesRead;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final List<Badge> badges = computeBadges(
      days: days ?? WorshipLog.history(),
      pagesRead: pagesRead ?? AppStorage.getInt(K.khatmaRead, 0),
    );
    final List<Badge> worship = <Badge>[
      for (final Badge badge in badges)
        if (badge.family == 'worship') badge,
    ];
    final List<Badge> khatma = <Badge>[
      for (final Badge badge in badges)
        if (badge.family == 'khatma') badge,
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: <Widget>[
        Text(
          S.badgesSubtitle,
          style: textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.7,
          ),
        ),
        const SizedBox(height: 8),
        // فاصل ذهبي بين المقدمة وأقسام الأوسمة.
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: RoyalRule(height: 12),
        ),
        const SizedBox(height: 8),
        _section(context, S.badgesWorship, worship),
        const SizedBox(height: 12),
        _section(context, S.badgesKhatma, khatma),
      ],
    );
  }

  Widget _section(BuildContext context, String title, List<Badge> badges) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final int done = badges
        .where((Badge badge) => badge.achieved)
        .length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  title,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(
                  '${S.badgesAchieved} ${arabicNumber(done)} ${S.badgesOf} '
                  '${arabicNumber(badges.length)}',
                  style: textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            for (final Badge badge in badges) _row(context, badge),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, Badge badge) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final Color color = badge.achieved
        ? theme.colorScheme.secondary
        : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.75);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            badge.achieved ? Icons.workspace_premium : Icons.radio_button_unchecked,
            size: 18,
            color: color,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  badge.title,
                  style: textTheme.titleSmall?.copyWith(
                    color: color,
                    fontWeight: badge.achieved
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  badge.condition,
                  style: textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
