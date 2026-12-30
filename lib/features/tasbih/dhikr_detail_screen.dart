import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import '../../core/brand.dart';
import 'tasbih_dhikr_library.dart';
import 'tasbih_texts.dart';

/// تفاصيل ذكر واحد: نصّه، وعدده المستحب، وفضله، ومرجعه.
/// «التسبيح بهذا الذكر» بيرجع `true` للشاشة اللي فتحت التفاصيل.
class DhikrDetailScreen extends StatelessWidget {
  const DhikrDetailScreen({super.key, required this.dhikr});

  final TasbihDhikr dhikr;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color gold = isDark ? Brand.goldBright : Brand.goldDeep;

    return Scaffold(
      appBar: AppBar(title: const Text(TasbihTexts.dhikrTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: <Widget>[
            Text(
              dhikr.text,
              textAlign: TextAlign.center,
              style: theme.textTheme.displaySmall?.copyWith(
                fontFamily: 'Amiri',
                fontSize: 30,
                height: 1.7,
                fontWeight: FontWeight.w700,
                color: gold,
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: gold.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: gold.withValues(alpha: 0.35)),
                ),
                child: Text(
                  '${TasbihTexts.recommended} · ${arabicNumber(dhikr.count)} ${TasbihTexts.repeatUnit}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: gold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 22),
            _Section(
              title: TasbihTexts.virtue,
              icon: Icons.auto_awesome_rounded,
              child: Text(
                dhikr.fadl,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontFamily: 'Amiri',
                  // النصوص الطويلة بتتصغّر شوية عشان تفضل مقروءة من غير قص.
                  fontSize: dhikr.fadl.length > 220 ? 16.5 : 19,
                  height: 2.0,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(height: 14),
            _Section(
              title: TasbihTexts.source,
              icon: Icons.menu_book_rounded,
              child: Text(
                arabicDigits(dhikr.attribution),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                  height: 1.8,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                TasbihTexts.countNote,
                style: theme.textTheme.bodySmall?.copyWith(
                  height: 1.8,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(true),
              icon: const Icon(Icons.touch_app_rounded, size: 20),
              label: const Text(TasbihTexts.useDhikr),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color gold = isDark ? Brand.goldBright : Brand.goldDeep;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(icon, size: 15, color: gold),
                const SizedBox(width: 6),
                Text(
                  title,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: gold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}
