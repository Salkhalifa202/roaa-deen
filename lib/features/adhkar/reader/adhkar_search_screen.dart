import 'package:material_ui/material_ui.dart';

import '../../../core/strings.dart';
import '../../../data/adhkar_repository.dart';
import '../../../data/models.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/royal_ornament.dart';


/// بحث فوري في الأذكار: بيقرأ النص المخزّن، والتطبيع للمطابقة فقط.
class AdhkarSearchScreen extends StatefulWidget {
  const AdhkarSearchScreen({
    super.key,
    required this.repository,
    required this.onOpen,
  });

  final AdhkarRepository repository;
  final void Function(String categoryId, int index) onOpen;

  @override
  State<AdhkarSearchScreen> createState() => _AdhkarSearchScreenState();
}

class _AdhkarSearchScreenState extends State<AdhkarSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  AdhkarBook? _book;
  List<(DhikrCategory, int, Dhikr)> _hits = const [];

  @override
  void initState() {
    super.initState();
    widget.repository.load().then((book) {
      if (mounted) setState(() => _book = book);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _run(String query) {
    final book = _book;
    final needle = _normalise(query);
    if (book == null || needle.isEmpty) {
      setState(() => _hits = const []);
      return;
    }
    final hits = <(DhikrCategory, int, Dhikr)>[];
    for (final category in book.categories) {
      for (var i = 0; i < category.items.length; i++) {
        final dhikr = category.items[i];
        if (_normalise(dhikr.text).contains(needle)) {
          hits.add((category, i, dhikr));
          if (hits.length >= 60) break;
        }
      }
    }
    setState(() => _hits = hits);
  }

  static String _normalise(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      if ((rune >= 0x0610 && rune <= 0x061A) ||
          (rune >= 0x064B && rune <= 0x065F) ||
          rune == 0x0670 ||
          (rune >= 0x06D6 && rune <= 0x06ED)) {
        continue;
      }
      var char = String.fromCharCode(rune);
      if (char == 'أ' || char == 'إ' || char == 'آ') char = 'ا';
      if (char == 'ى') char = 'ي';
      if (char == 'ة') char = 'ه';
      buffer.write(char);
    }
    return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: royalAppBar(context, title: S.adhkarSearch),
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
                  hintText: S.adhkarSearchHint,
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
            if (_book == null)
              const Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              )
            else if (_hits.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  _controller.text.isEmpty ? S.adhkarSearchHint : S.quranNoResults,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.7,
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
                    final (category, itemIndex, dhikr) = _hits[index];
                    return Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => widget.onOpen(category.id, itemIndex),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                category.title,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.secondary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                dhikr.text,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textDirection: TextDirection.rtl,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontFamily: AppTheme.adhkarFont,
                                  // الحركات والرموز (ﷺ و۝) مش كلها في Scheherazade، فـAmiri
                                  // احتياطي بيمنع المربع الأسود.
                                  fontFamilyFallback: const <String>[AppTheme.textFont],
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
