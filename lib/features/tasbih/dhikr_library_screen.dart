import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import '../../core/brand.dart';
import 'dhikr_detail_screen.dart';
import 'tasbih_dhikr_library.dart';
import 'tasbih_texts.dart';

/// مكتبة أذكار المسبحة: كل ذكر بعدده المستحب وفضله ومرجعه.
/// الضغط على ذكر بيفتح تفاصيله، ومنها يبدأ التسبيح بيه.
class DhikrLibraryScreen extends StatelessWidget {
  const DhikrLibraryScreen({super.key});

  Future<void> _open(BuildContext context, TasbihDhikr dhikr) async {
    final bool? start = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => DhikrDetailScreen(dhikr: dhikr),
      ),
    );
    if (start == true && context.mounted) {
      Navigator.of(context).pop(dhikr);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text(TasbihTexts.library)),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: tasbihLibrary.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (BuildContext context, int index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
                child: Row(
                  children: <Widget>[
                    Icon(Icons.auto_awesome_rounded,
                        size: 16,
                        color: isDark ? Brand.goldBright : Brand.goldDeep),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        TasbihTexts.librarySubtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }
            final TasbihDhikr dhikr = tasbihLibrary[index - 1];
            return _DhikrTile(
              dhikr: dhikr,
              onTap: () => _open(context, dhikr),
            );
          },
        ),
      ),
    );
  }
}

class _DhikrTile extends StatelessWidget {
  const _DhikrTile({required this.dhikr, required this.onTap});

  final TasbihDhikr dhikr;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      dhikr.text,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontFamily: 'Amiri',
                        fontSize: 21,
                        height: 1.6,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _CountPill(count: dhikr.count),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: <Widget>[
                  Icon(Icons.auto_awesome_rounded,
                      size: 11,
                      color: isDark ? Brand.goldBright : Brand.goldDeep),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      dhikr.topic,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Brand.goldBright : Brand.goldDeep,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                // النص كامل من غير قص: النص الطويل بيمدّ الكارت.
                dhikr.fadl,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: 'Amiri',
                  fontSize: 14,
                  height: 1.9,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Icon(Icons.menu_book_rounded,
                      size: 12,
                      color: isDark ? Brand.goldBright : Brand.goldDeep),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      arabicDigits(dhikr.attribution),
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 11,
                        color: isDark ? Brand.goldBright : Brand.goldDeep,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: (isDark ? Brand.goldBright : Brand.gold).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: (isDark ? Brand.goldBright : Brand.gold).withValues(alpha: 0.35),
        ),
      ),
      child: Text(
        '${arabicNumber(count)} ${TasbihTexts.repeatUnit}',
        style: theme.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: isDark ? Brand.goldBright : Brand.goldDeep,
        ),
      ),
    );
  }
}
