import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import '../../core/brand.dart';
import 'tasbih_my_adhkar.dart';
import 'tasbih_texts.dart';

/// «أذكاري»: أذكار المستخدم الشخصية، منفصلة عن المكتبة المأثورة.
/// كل كارت مكتوب عليه إنه شخصي، ومفيش سطر مصدر ولا فضل.
class MyAdhkarScreen extends StatefulWidget {
  const MyAdhkarScreen({super.key});

  @override
  State<MyAdhkarScreen> createState() => _MyAdhkarScreenState();
}

class _MyAdhkarScreenState extends State<MyAdhkarScreen> {
  late List<MyDhikr> _items = MyAdhkarStore.load();

  Future<void> _add() async {
    final _Draft? draft = await showDialog<_Draft>(
      context: context,
      builder: (_) => const _AddDhikrDialog(),
    );
    if (draft == null) return;
    await MyAdhkarStore.add(draft.text, draft.count);
    if (!mounted) return;
    setState(() => _items = MyAdhkarStore.load());
  }

  Future<void> _delete(MyDhikr dhikr) async {
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text(TasbihTexts.delete),
        content: const Text(TasbihTexts.deleteQuestion),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(TasbihTexts.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(TasbihTexts.delete),
          ),
        ],
      ),
    );
    if (yes != true) return;
    await MyAdhkarStore.remove(dhikr.id);
    if (!mounted) return;
    setState(() => _items = MyAdhkarStore.load());
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color gold = isDark ? Brand.goldBright : Brand.goldDeep;

    return Scaffold(
      appBar: AppBar(title: const Text(TasbihTexts.myAdhkar)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(Icons.edit_note_rounded, size: 16, color: gold),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      TasbihTexts.myAdhkarSubtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _add,
                style: FilledButton.styleFrom(
                  backgroundColor: gold,
                  foregroundColor: isDark ? Brand.ink : Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.add_rounded),
                label: const Text(TasbihTexts.myAdhkarAdd),
              ),
            ),
            const SizedBox(height: 12),
            if (_items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 56),
                child: Column(
                  children: <Widget>[
                    Icon(Icons.edit_note_rounded, size: 40, color: gold),
                    const SizedBox(height: 12),
                    Text(
                      TasbihTexts.myAdhkarEmpty,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            for (final MyDhikr dhikr in _items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _MyDhikrTile(
                  dhikr: dhikr,
                  gold: gold,
                  onUse: () => Navigator.of(context).pop(dhikr.toDhikr()),
                  onDelete: () => _delete(dhikr),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MyDhikrTile extends StatelessWidget {
  const _MyDhikrTile({
    required this.dhikr,
    required this.gold,
    required this.onUse,
    required this.onDelete,
  });

  final MyDhikr dhikr;
  final Color gold;
  final VoidCallback onUse;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onUse,
        onLongPress: onDelete,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // القائمة على حرف الكارت، مش عنصر سايب في الفراغ.
                  PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    iconSize: 18,
                    tooltip: TasbihTexts.delete,
                    icon: Icon(Icons.more_vert_rounded, color: gold),
                    onSelected: (_) => onDelete(),
                    itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                      const PopupMenuItem<String>(
                        value: 'delete',
                        child: Text(TasbihTexts.delete),
                      ),
                    ],
                  ),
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
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: gold.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: gold.withValues(alpha: 0.35)),
                    ),
                    child: Text(
                      '${arabicNumber(dhikr.count)} ${TasbihTexts.repeatUnit}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: gold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Icon(Icons.person_outline_rounded, size: 12, color: gold),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      TasbihTexts.myAdhkarBadge,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: gold,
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

class _Draft {
  const _Draft(this.text, this.count);
  final String text;
  final int count;
}

class _AddDhikrDialog extends StatefulWidget {
  const _AddDhikrDialog();

  @override
  State<_AddDhikrDialog> createState() => _AddDhikrDialogState();
}

class _AddDhikrDialogState extends State<_AddDhikrDialog> {
  final TextEditingController _text = TextEditingController();
  int _count = 33;
  bool _valid = false;

  @override
  void initState() {
    super.initState();
    _text.addListener(() {
      final bool next = _text.text.trim().isNotEmpty;
      if (next != _valid) setState(() => _valid = next);
    });
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color gold = theme.brightness == Brightness.dark
        ? Brand.goldBright
        : Brand.goldDeep;

    return AlertDialog(
      title: const Text(TasbihTexts.myAdhkarAdd),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            TextField(
              controller: _text,
              autofocus: true,
              minLines: 1,
              maxLines: 4,
              textAlign: TextAlign.right,
              style: const TextStyle(fontFamily: 'Amiri', fontSize: 19),
              decoration: const InputDecoration(
                labelText: TasbihTexts.myDhikrText,
                hintText: TasbihTexts.myDhikrHint,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              TasbihTexts.myDhikrCount,
              style: theme.textTheme.labelMedium?.copyWith(color: gold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: <Widget>[
                for (final int value in const <int>[33, 99, 100, 1000])
                  ChoiceChip(
                    selected: _count == value,
                    onSelected: (_) => setState(() => _count = value),
                    label: Text(arabicNumber(value)),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(TasbihTexts.cancel),
        ),
        FilledButton(
          onPressed: _valid
              ? () => Navigator.of(context)
                  .pop(_Draft(_text.text.trim(), _count))
              : null,
          child: const Text(TasbihTexts.save),
        ),
      ],
    );
  }
}
