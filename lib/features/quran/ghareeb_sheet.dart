import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import '../../core/strings.dart';
import '../../theme/app_theme.dart';
import 'ghareeb.dart';

/// ورقة غريب الآية: كلمات الآية اللي في «السراج» ومعانيها.
class GhareebSheet extends StatefulWidget {
  const GhareebSheet({
    super.key,
    required this.surah,
    required this.ayah,
    required this.surahName,
  });

  final int surah;
  final int ayah;
  final String surahName;

  @override
  State<GhareebSheet> createState() => _GhareebSheetState();
}

class _GhareebSheetState extends State<GhareebSheet> {
  GhareebContent? _content;

  @override
  void initState() {
    super.initState();
    GhareebContent.load().then((GhareebContent content) {
      if (!mounted) return;
      setState(() => _content = content);
    }).catchError((Object _) {});
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final GhareebContent? content = _content;
    final List<GhareebEntry> list =
        content?.forAyah(widget.surah, widget.ayah) ?? const <GhareebEntry>[];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                '${S.ghareebTitle} · سورة ${widget.surahName} · '
                '${S.ayahWord} ${arabicNumber(widget.ayah)}',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                content?.source ?? S.ghareebSource,
                style: textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              if (content == null)
                const Center(child: CircularProgressIndicator())
              else if (list.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Text(
                    S.ghareebEmpty,
                    style: textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: list.length,
                    separatorBuilder: (_, _) => Divider(
                      height: 20,
                      color: theme.dividerColor,
                    ),
                    itemBuilder: (BuildContext context, int i) {
                      final GhareebEntry e = list[i];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(
                            e.word,
                            style: textTheme.titleSmall?.copyWith(
                              fontFamily: AppTheme.textFont,
                              color: theme.colorScheme.secondary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            e.text,
                            style: textTheme.bodyMedium?.copyWith(
                              height: 1.9,
                              fontFamily: AppTheme.textFont,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
