import 'package:material_ui/material_ui.dart';

import '../../core/strings.dart';
import 'backup.dart';

/// كارت النسخ الاحتياطي والاسترجاع في الإعدادات.
class BackupCard extends StatelessWidget {
  const BackupCard({super.key});

  Future<void> _restore(BuildContext context) async {
    final TextEditingController controller = TextEditingController();
    final int? count = await showDialog<int>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text(S.backupRestore),
        content: TextField(
          controller: controller,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: S.backupPasteHint,
            border: OutlineInputBorder(),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(S.cancel),
          ),
          FilledButton(
            onPressed: () async {
              final int restored = await Backup.restore(controller.text);
              if (context.mounted) Navigator.of(context).pop(restored);
            },
            child: const Text(S.backupRestore),
          ),
        ],
      ),
    );
    if (!context.mounted || count == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          count < 0 ? S.backupInvalid : '${S.backupRestored} $count',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              S.backupTitle,
              style: textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.secondary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              S.backupNote,
              style: textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.7,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: Backup.share,
                    icon: const Icon(Icons.ios_share_rounded, size: 18),
                    label: const Text(S.backupExport),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _restore(context),
                    icon: const Icon(Icons.restore_rounded, size: 18),
                    label: const Text(S.backupRestore),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
