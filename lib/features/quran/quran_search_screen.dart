import 'package:material_ui/material_ui.dart';

import '../../core/strings.dart';
import '../../theme/app_theme.dart';
import 'quran_repository.dart';
import 'quran_search.dart';
import 'surah_reader_screen.dart';

/// بحث في النص القرآني. البحث بيقرأ النص المخزّن، ومش بيعدّله ولا بيعرضه مطبّع.
class QuranSearchScreen extends StatefulWidget {
  const QuranSearchScreen({
    super.key,
    required this.repository,
    required this.search,
  });

  final QuranRepository repository;
  final QuranSearch search;

  @override
  State<QuranSearchScreen> createState() => _QuranSearchScreenState();
}

class _QuranSearchScreenState extends State<QuranSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  List<QuranHit> _hits = const <QuranHit>[];
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    widget.search.prepare().then((_) {
      if (mounted) setState(() => _ready = true);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _run(String query) {
    setState(() {
      _hits = _ready ? widget.search.search(query) : const <QuranHit>[];
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text(S.quranSearch)),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TextField(
                controller: _controller,
                autofocus: true,
                textDirection: TextDirection.rtl,
                onChanged: _run,
                decoration: InputDecoration(
                  hintText: S.quranSearchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: theme.colorScheme.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: theme.dividerColor),
                  ),
                ),
              ),
            ),
            if (!_ready)
              const Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              )
            else if (_controller.text.trim().isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  S.quranSearchHint,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.7,
                  ),
                ),
              )
            else if (_hits.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  S.quranNoResults,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: _hits.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final hit = _hits[index];
                    return Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => SurahReaderScreen(
                                repository: widget.repository,
                                surahIndex: hit.surah,
                                initialAyah: hit.ayah,
                              ),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                hitLabel(hit),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.secondary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                hit.text,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textDirection: TextDirection.rtl,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontFamily: AppTheme.textFont,
                                  fontSize: 18,
                                  height: 1.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
