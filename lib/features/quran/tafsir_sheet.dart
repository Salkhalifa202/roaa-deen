import 'package:material_ui/material_ui.dart';

import '../../core/storage.dart';

import '../../core/arabic_digits.dart';
import '../../core/strings.dart';
import '../../theme/app_theme.dart';
import 'tafsir.dart';

/// نافذة تفسير آية واحدة: تفسير واحد في المرة، والتبديل من قايمة.
class TafsirSheet extends StatefulWidget {
  const TafsirSheet({
    super.key,
    required this.surah,
    required this.ayah,
    required this.surahName,
    this.repository,
    this.initialEdition = 0,
  });

  final int surah;
  final int ayah;
  final String surahName;
  final TafsirRepository? repository;
  final int initialEdition;

  @override
  State<TafsirSheet> createState() => _TafsirSheetState();
}

class _TafsirSheetState extends State<TafsirSheet> {
  late final TafsirRepository _repository = widget.repository ?? TafsirRepository();
  late int _edition = widget.initialEdition;
  bool _loading = true;
  bool _failed = false;
  String? _text;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
      _text = null;
    });
    try {
      final String? text = await _repository.load(
        tafsirEditions[_edition],
        widget.surah,
        widget.ayah,
      );
      if (!mounted) return;
      setState(() {
        _text = text;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    S.tafsirTitle,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${widget.surahName} · ${S.ayahWord} '
                  '${arabicNumber(widget.ayah)}',
                  style: textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                // مسافة في آخر الصف عشان الشريحة ما تتقصّش على الحرف.
                padding: const EdgeInsetsDirectional.only(end: 28),
                itemCount: tafsirEditions.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (BuildContext context, int index) {
                  final TafsirEdition edition = tafsirEditions[index];
                  return ChoiceChip(
                    label: Text(edition.label),
                    selected: index == _edition,
                    showCheckmark: false,
                    onSelected: (bool value) {
                      if (!value || index == _edition) return;
                      setState(() => _edition = index);
                      // الطبعة المختارة بتتحفظ: القارئ اللي بيحب المختصر
                      // مش عايز يختاره كل مرة يفتح التفسير.
                      AppStorage.setString(K.quranTafsirEdition, '$index');
                      _load();
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            Flexible(child: _body(theme, textTheme)),
          ],
        ),
      ),
    );
  }

  Widget _body(ThemeData theme, TextTheme textTheme) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 28),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    if (_failed) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              S.tafsirFailed,
              style: textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
                height: 1.7,
              ),
            ),
            const SizedBox(height: 10),
            TextButton(onPressed: _load, child: const Text(S.retry)),
          ],
        ),
      );
    }
    final String? text = _text;
    if (text == null || text.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Text(
          S.tafsirEmpty,
          style: textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.7,
          ),
        ),
      );
    }
    return SingleChildScrollView(
      child: Text(
        text,
        textAlign: TextAlign.start,
        style: TextStyle(
          fontFamily: AppTheme.uiFont,
          fontSize: 14,
          height: 1.95,
          color: theme.colorScheme.onSurface,
        ),
      ),
    );
  }
}
