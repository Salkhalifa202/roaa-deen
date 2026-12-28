import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

import '../../core/strings.dart';
import '../../theme/app_theme.dart';
import 'quran_repository.dart';
import 'tafsir_sheet.dart';

/// قراءة سورة: النص العثماني كما هو، رقم كل آية، وعلامة قراءة تُحفظ.
class SurahReaderScreen extends StatefulWidget {
  const SurahReaderScreen({
    super.key,
    required this.repository,
    required this.surahIndex,
    this.initialAyah,
    this.audioOffline = false,
  });

  final QuranRepository repository;
  final int surahIndex;
  final int? initialAyah;

  /// التلاوة الصوتية للسورة دي متنزّلة على الجهاز للتلاوة المختارة.
  final bool audioOffline;

  @override
  State<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends State<SurahReaderScreen> {
  final ScrollController _scroll = ScrollController();
  double _fontSize = 26;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreScroll());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _restoreScroll() {
    final ayah = widget.initialAyah;
    if (ayah == null || !_scroll.hasClients) return;
    // قفزة تقريبية لمكان الآية المحفوظة؛ القراءة نفسها هي المرجع.
    final ratio = (ayah / (widget.repository.surah(widget.surahIndex)?.ayahs.length ?? 1))
        .clamp(0.0, 1.0);
    final target = _scroll.position.maxScrollExtent * ratio;
    _scroll.jumpTo(target);
  }

  /// الضغط على آية: تفسيرها أو حفظ علامة القراءة.
  Future<void> _ayahActions(Ayah ayah) async {
    final String? action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.menu_book_rounded),
              title: const Text(S.tafsirTitle),
              onTap: () => Navigator.of(context).pop('tafsir'),
            ),
            ListTile(
              leading: const Icon(Icons.bookmark_add_outlined),
              title: const Text(S.ayahMarkAction),
              onTap: () => Navigator.of(context).pop('mark'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (action == 'tafsir') {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (BuildContext context) => ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.82,
          ),
          child: TafsirSheet(
            surah: widget.surahIndex + 1,
            ayah: ayah.number,
            surahName:
                widget.repository.surah(widget.surahIndex)?.meta.name ?? '',
          ),
        ),
      );
    } else if (action == 'mark') {
      await _mark(ayah);
    }
  }

  Future<void> _mark(Ayah ayah) async {
    await HapticFeedback.selectionClick();
    await widget.repository.saveMark(
      surah: widget.surahIndex,
      ayah: ayah.number,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${S.markSaved} · ${S.ayahWord} ${ayah.number}'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final surah = widget.repository.surah(widget.surahIndex);

    if (surah == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'سورة ${surah.meta.name}',
          style: textTheme.titleLarge?.copyWith(
            fontFamily: AppTheme.textFont,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: <Widget>[
          if (widget.audioOffline)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Chip(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                avatar: Icon(
                  Icons.offline_pin_rounded,
                  size: 14,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                label: Text(
                  S.quranOfflineBadge,
                  style: textTheme.labelSmall,
                ),
              ),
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
        child: ListView.builder(
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          itemCount: surah.ayahs.length + 2,
          itemBuilder: (context, index) {
            if (index == 0) {
              // ملف تنزيل بيحط البسملة في أول آية من كل سورة (ما عدا التوبة)،
              // فمفيش هيدر بسملة منفصل هنا — عرضها مرتين هيبقى غلط.
              return Column(
                children: <Widget>[
                  Container(
                    height: 1,
                    color: theme.dividerColor,
                    margin: const EdgeInsets.only(bottom: 16),
                  ),
                ],
              );
            }
            if (index == surah.ayahs.length + 1) {
              return Padding(
                padding: const EdgeInsets.only(top: 18),
                child: Text(
                  S.quranNotice,
                  style: textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.7,
                  ),
                ),
              );
            }
            final ayah = surah.ayahs[index - 1];
            return InkWell(
              onTap: () => _ayahActions(ayah),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      ayah.text,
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
                          color: theme.colorScheme.secondary
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${ayah.number}',
                          style: textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.secondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
