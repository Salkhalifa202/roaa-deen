import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import '../../core/brand.dart';
import '../../core/strings.dart';
import '../../theme/app_theme.dart';
import 'quran_repository.dart';
import 'tajweed.dart';

/// وضع قراءة التجويد: نص منفصل عن نص المصحف، ملوّن حسب قواعد التجويد.
///
/// النص هنا هو نص Quran.com (uthmani_tajweed) زي ما وصل بالبايت — مفيش
/// تبديل ولا تطبيع. عشان كده هو وضع قراءة لوحده، والنص الأساسي في التطبيق
/// ما بيتغيّرش.
class TajweedScreen extends StatefulWidget {
  const TajweedScreen({
    super.key,
    required this.repository,
    required this.surahIndex,
    this.initialAyah,
  });

  final QuranRepository repository;
  /// رقم السورة (١..١١٤).
  final int surahIndex;
  final int? initialAyah;

  @override
  State<TajweedScreen> createState() => _TajweedScreenState();
}

class _TajweedScreenState extends State<TajweedScreen> {
  TajweedText? _text;
  bool _failed = false;
  double _fontSize = 26;

  @override
  void initState() {
    super.initState();
    TajweedText.load().then((TajweedText text) {
      if (!mounted) return;
      setState(() => _text = text);
    }).catchError((Object _) {
      if (!mounted) return;
      setState(() => _failed = true);
    });
  }

  void _legend() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (BuildContext context) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.82,
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            children: <Widget>[
              Text(
                S.tajweedLegendTitle,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                S.tajweedSeparateNote,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 14),
              for (final TajweedRule rule in tajweedLegendRules)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: rule.color,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          rule.labelAr,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 10),
              Text(
                S.tajweedSilentNote,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                S.tajweedSourceNote,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  height: 1.7,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final Surah? surah = widget.repository.surah(widget.surahIndex);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            '${S.tajweedTitle} · ${surah?.meta.name ?? ''}',
            style: textTheme.titleLarge?.copyWith(
              fontFamily: AppTheme.textFont,
              fontWeight: FontWeight.w700,
            ),
          ),
          actions: <Widget>[
            IconButton(
              tooltip: S.tajweedLegendTitle,
              onPressed: _legend,
              icon: const Icon(Icons.info_outline_rounded),
            ),
            IconButton(
              tooltip: S.textSmaller,
              onPressed: () => setState(
                () => _fontSize = (_fontSize - 2).clamp(18, 40),
              ),
              icon: const Icon(Icons.text_decrease_rounded),
            ),
            IconButton(
              tooltip: S.textBigger,
              onPressed: () => setState(
                () => _fontSize = (_fontSize + 2).clamp(18, 40),
              ),
              icon: const Icon(Icons.text_increase_rounded),
            ),
          ],
        ),
        body: SafeArea(
          child: _failed
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Text(
                      S.tajweedLoadFailed,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium,
                    ),
                  ),
                )
              : _text == null
                  ? const Center(child: CircularProgressIndicator())
                  : _body(context, surah),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, Surah? surah) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    if (surah == null) return const SizedBox.shrink();
    final TajweedText text = _text!;

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      itemCount: surah.ayahs.length + 1,
      itemBuilder: (BuildContext context, int index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.palette_outlined,
                    size: 18,
                    color: theme.colorScheme.secondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      S.tajweedBanner,
                      style: textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        final Ayah ayah = surah.ayahs[index - 1];
        final String? markup = text.markup(widget.surahIndex, ayah.number);
        final List<TajweedWord> words =
            markup == null ? const <TajweedWord>[] : tajweedWords(markup);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text.rich(
                TextSpan(
                  children: <InlineSpan>[
                    for (final TajweedWord word in words)
                      TextSpan(
                        text: word.text,
                        style: TextStyle(
                          color: word.rule?.color ??
                              theme.colorScheme.onSurface,
                        ),
                      ),
                  ],
                ),
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: AppTheme.textFont,
                  fontSize: _fontSize,
                  height: 2.0,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.secondary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    arabicNumber(ayah.number),
                    style: textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.secondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// عنوان الوضع كما هو معتمد في التطبيق.
String get tajweedModeLabel => '${Brand.appNameAr} · ${S.tajweedTitle}';
