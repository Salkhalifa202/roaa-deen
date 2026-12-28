import 'package:material_ui/material_ui.dart';

import '../../core/brand.dart';
import '../../core/strings.dart';

/// تبويب القرآن الكريم — الشاشة موجودة في الهيكل من البداية،
/// والمحتوى (فهرس السور + النص العثماني + حفظ علامة القراءة) هو المرحلة الجاية.
class QuranScreen extends StatelessWidget {
  const QuranScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.secondary.withValues(alpha: 0.12),
                ),
                child: Icon(
                  Icons.menu_book_rounded,
                  size: 34,
                  color: theme.colorScheme.secondary,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                S.navQuran,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                S.quranComingSoon,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                Brand.appNameAr,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
