import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../core/strings.dart';
import 'quran_downloads.dart';
import 'quran_repository.dart';
import 'reciters.dart';
import '../../core/arabic_digits.dart';

/// تنسيق الحجم بالعربي: «12.4 ميجا» أو «764 كيلو».
String formatAudioBytes(int? bytes) {
  if (bytes == null || bytes <= 0) return S.quranSizeUnknown;
  if (bytes >= 1024 * 1024) {
    final double mb = bytes / (1024 * 1024);
    return '${arabicDigits(mb.toStringAsFixed(mb >= 100 ? 0 : 1))} ميجا';
  }
  return '${arabicNumber((bytes / 1024).round())} كيلو';
}

/// قائمة السور المتنزّلة للتلاوة المختارة: الحجم، والمساحة الكلية، والمسح.
class QuranDownloadsScreen extends StatefulWidget {
  const QuranDownloadsScreen({
    super.key,
    required this.recitation,
    required this.reciterName,
    required this.downloads,
  });

  final QuranRecitation recitation;
  final String reciterName;
  final QuranDownloads downloads;

  @override
  State<QuranDownloadsScreen> createState() => _QuranDownloadsScreenState();
}

class _QuranDownloadsScreenState extends State<QuranDownloadsScreen> {
  final QuranRepository _repository = QuranRepository.instance;
  bool _loading = true;
  int _totalBytes = 0;
  List<(int, int)> _rows = <(int, int)>[];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await _repository.load();
    final Set<int> surahs =
        await widget.downloads.storage.downloadedSurahs(widget.recitation.code);
    final List<int> sorted = surahs.toList()..sort();
    final List<(int, int)> rows = <(int, int)>[];
    int total = 0;
    for (final int surah in sorted) {
      final File file = widget.downloads.storage
          .fileFor(widget.recitation.code, surah);
      final int size = await file.exists() ? await file.length() : 0;
      total += size;
      rows.add((surah, size));
    }
    if (!mounted) return;
    setState(() {
      _rows = rows;
      _totalBytes = total;
      _loading = false;
    });
  }

  Future<void> _delete(int surah) async {
    await widget.downloads.delete(widget.recitation.code, surah);
    await _load();
  }

  Future<void> _deleteAll() async {
    final bool? sure = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text(S.quranDeleteAll),
        content: Text(
          '${arabicNumber(_rows.length)} سورة ستُحذف من الجهاز '
          '(${formatAudioBytes(_totalBytes)}).',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(S.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(S.quranDeleteAll),
          ),
        ],
      ),
    );
    if (sure != true) return;
    for (final (int surah, _) in List<(int, int)>.of(_rows)) {
      await widget.downloads.delete(widget.recitation.code, surah);
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text(S.quranDownloadsTitle),
        actions: <Widget>[
          if (_rows.isNotEmpty)
            IconButton(
              tooltip: S.quranDeleteAll,
              onPressed: _deleteAll,
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _rows.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Text(
                      S.quranDownloadsEmpty,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                  children: <Widget>[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              Icons.sd_storage_outlined,
                              size: 18,
                              color: theme.colorScheme.secondary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${widget.reciterName} · '
                                '${widget.recitation.label}',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            Text(
                              formatAudioBytes(_totalBytes),
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final (int surah, int size) in _rows)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Card(
                          child: ListTile(
                            leading: Icon(
                              Icons.offline_pin_rounded,
                              color: theme.colorScheme.secondary,
                              size: 20,
                            ),
                            title: Text(
                              'سورة ${_repository.surah(surah)?.meta.name ?? surah}',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(formatAudioBytes(size)),
                            trailing: IconButton(
                              tooltip: S.quranDeleteDownloadTitle,
                              onPressed: () => _delete(surah),
                              icon: const Icon(Icons.delete_outline_rounded),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
    );
  }
}
