import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/strings.dart';
import '../../theme/app_theme.dart';
import 'quran_repository.dart';
import 'quran_search.dart';
import 'quran_search_screen.dart';
import 'surah_reader_screen.dart';

/// تبويب القرآن: فهرس السور، متابعة القراءة، وسطر المصدر والرخصة.
class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  final QuranRepository _repository = QuranRepository.instance;
  late final QuranSearch _search = QuranSearch(_repository);
  bool _loading = true;
  bool _showJuz = false;
  List<JuzStart> _juzs = const <JuzStart>[];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await _repository.load();
    final juzs = await _search.juzStarts();
    if (mounted) {
      setState(() {
        _juzs = juzs;
        _loading = false;
      });
    }
  }

  Future<void> _open(int surah, {int? ayah}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SurahReaderScreen(
          repository: _repository,
          surahIndex: surah,
          initialAyah: ayah,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final surahs = _repository.surahs;
    final rows = _showJuz ? _juzs.length : surahs.length;
    final lastSurah = _repository.lastSurah;
    final lastAyah = _repository.lastAyah;

    return SafeArea(
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        itemCount: rows + 3,
        itemBuilder: (context, position) {
          if (position == 0) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text(
                      S.quranTitle,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: S.quranSearch,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => QuranSearchScreen(
                            repository: _repository,
                            search: _search,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.search_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.verified_outlined,
                      size: 13,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${S.quranSourceLine} '
                        '${_repository.textMeta['text_type'] ?? ''} · '
                        'v${_repository.textMeta['version'] ?? ''}',
                        style: textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => launchUrl(
                        Uri.parse('https://tanzil.net'),
                        mode: LaunchMode.externalApplication,
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 32),
                      ),
                      child: const Text('tanzil.net'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    ChoiceChip(
                      label: const Text(S.surahsTab),
                      selected: !_showJuz,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _showJuz = false),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text(S.juzsTab),
                      selected: _showJuz,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _showJuz = true),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (!_showJuz && lastSurah != null)
                  Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: () => _open(lastSurah, ayah: lastAyah),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: <Widget>[
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: theme.colorScheme.secondary
                                    .withValues(alpha: 0.14),
                              ),
                              child: Icon(
                                Icons.bookmark_added_rounded,
                                color: theme.colorScheme.secondary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    S.continueReading,
                                    style: textTheme.labelSmall?.copyWith(
                                      color:
                                          theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  Text(
                                    '${_repository.surah(lastSurah)?.meta.name ?? ''}'
                                    ' · ${S.ayahWord} $lastAyah',
                                    style: textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_left_rounded,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 6),
              ],
            );
          }
          if (position == rows + 2) {
            return Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(
                S.quranNotice,
                style: textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.7,
                ),
              ),
            );
          }
          if (_showJuz) {
            final juz = _juzs[position - 1];
            final start = _repository.surah(juz.surah)?.meta;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _open(juz.surah, ayah: juz.ayah),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.secondary
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${juz.index}',
                            style: textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.secondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '${S.juzWord} ${juz.index} · '
                            '${start?.name ?? ''} ${juz.ayah}',
                            style: textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_left_rounded,
                          size: 18,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }
          final meta = surahs[position - 1];
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => _open(meta.index),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.secondary
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${meta.index}',
                          style: textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.secondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              meta.name,
                              style: textTheme.titleMedium?.copyWith(
                                fontFamily: AppTheme.textFont,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${meta.isMeccan ? S.meccan : S.medinan} · '
                              '${meta.ayas} ${S.ayahWord}',
                              style: textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_left_rounded,
                        size: 18,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
