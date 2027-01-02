import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import 'mutashabihat.dart';
import 'quran_repository.dart';

/// شاشة المتشابهات: بتفتح على الآية اللي القارئ واقف عليها، وبتعرض الآيات
/// التانية في نفس الإدخال، والكلمات اللي المصدر نصّ على اختلافها، وسطر
/// المصدر (الكتاب والصفحة).
class MutashabihatScreen extends StatefulWidget {
  const MutashabihatScreen({
    super.key,
    required this.ayahKey,
    this.repository,
  });

  /// «2:26» — الآية اللي القارئ عليها.
  final String ayahKey;
  final QuranRepository? repository;

  @override
  State<MutashabihatScreen> createState() => _MutashabihatScreenState();
}

class _MutashabihatScreenState extends State<MutashabihatScreen> {
  static const Color kGreen = Color(0xFF14442F);
  static const Color kGold = Color(0xFFCBA62A);
  static const Color kInk = Color(0xFF2A2118);
  static const Color kPaper = Color(0xFFFBF7E6);

  Mutashabihat? _index;
  QuranRepository? _repo;
  List<MutashabihatEntry> _entries = const <MutashabihatEntry>[];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final Mutashabihat index = await Mutashabihat.load();
    final QuranRepository repo = widget.repository ?? QuranRepository.instance;
    if (!repo.isLoaded) {
      try {
        await repo.load();
      } catch (_) {
        // من غير النص بنعرض الإحداثيات والمصدر بس.
      }
    }
    if (!mounted) return;
    setState(() {
      _index = index;
      _repo = repo;
      _entries = index.forAyah(widget.ayahKey);
    });
  }

  String _surahName(int number) {
    final QuranRepository? repo = _repo;
    final Surah? s = repo?.surah(number);
    return s?.meta.name ?? 'سورة $number';
  }

  String _label(String ayahKey) {
    final List<String> parts = ayahKey.split(':');
    if (parts.length != 2) return ayahKey;
    final int surah = int.tryParse(parts[0]) ?? 0;
    final int ayah = int.tryParse(parts[1]) ?? 0;
    return '${_surahName(surah)} ${arabicNumber(ayah)}';
  }

  String? _ayahText(MutashabihatMember m) {
    final Surah? s = _repo?.surah(m.surah);
    if (s == null) return null;
    for (final Ayah a in s.ayahs) {
      if (a.number == m.number) return a.text;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final bool loading = _index == null;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: kPaper,
        appBar: AppBar(
          backgroundColor: kPaper,
          elevation: 0,
          foregroundColor: kGreen,
          title: const Text(
            'متشابهات الألفاظ',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: kGreen,
            ),
          ),
        ),
        body: loading
            ? const Center(child: CircularProgressIndicator(color: kGreen))
            : ListView(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'الآية الحالية: ${_label(widget.ayahKey)}',
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: kGreen,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                      Text(
                        _entries.length == 1
                            ? 'مدخل واحد'
                            : '${arabicNumber(_entries.length)} مداخل',
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 11.5,
                          color: Color(0xFF6B6252),
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // المصدر مكتوب فوق القائمة: القارئ لازم يعرف القائمة دي
                  // تجميع آلي منشور ولا قائمة عالم، قبل ما يبني عليها حفظه.
                  const Text(
                    'المصدر: ${Mutashabihat.sourceLabel} — تجميع آلي '
                    'لتشابه الألفاظ، وليست قائمة عالم.',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 10.5,
                      color: Color(0xFF8C8474),
                      decoration: TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_entries.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Text(
                        'لا متشابهات مسجَّلة لهذه الآية في المصدر المفتوح.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 13,
                          color: Color(0xFF6B6252),
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                  for (final MutashabihatEntry entry in _entries)
                    _entryCard(entry),

                ],
              ),
      ),
    );
  }

  Widget _entryCard(MutashabihatEntry entry) {
    // نفس الكتاب ممكن ييجي بأكتر من معرّف (نسختين من نفس المرجع) — بنلمّ
    // العنوان مرة واحدة والمواضع وراه، بدل ما السطر يتكرر.
    // نفس الكتاب ممكن ييجي بأكتر من معرّف — بنلمّ العنوان مرة واحدة
    // والصفحات وراه، وبالعربي بس: مفيش لاتيني وسط السطر.
    final Map<String, List<String>> byRef = <String, List<String>>{};
    for (final String id in entry.sources.keys) {
      final String full = entry.sources[id] ?? '';
      if (full.isEmpty) continue;
      final int cut = full.indexOf('|');
      final String ref = cut < 0 ? full : full.substring(0, cut);
      final String pages = cut < 0 ? '' : full.substring(cut + 1);
      byRef.putIfAbsent(ref, () => <String>[]);
      if (pages.isNotEmpty && !byRef[ref]!.contains(pages)) {
        byRef[ref]!.add(pages);
      }
    }
    final List<String> sourceRefs = <String>[
      for (final String ref in byRef.keys)
        byRef[ref]!.isEmpty ? ref : '$ref — ${byRef[ref]!.join('، ')}',
    ];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE6DCC2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final MutashabihatMember m in entry.members)
            _memberRow(m),
          if (sourceRefs.isNotEmpty) ...<Widget>[
            const Divider(height: 18, color: Color(0xFFE6DCC2)),
            Text(
              'المصدر: ${sourceRefs.join(' · ')}',
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11,
                height: 1.4,
                color: Color(0xFF8A6A10),
                decoration: TextDecoration.none,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _memberRow(MutashabihatMember m) {
    final bool here = m.ayah == widget.ayahKey;
    final String? text = _ayahText(m);
    final List<String> words =
        (text ?? '').split(RegExp(r'\s+')).where((String w) => w.isNotEmpty).toList();
    final bool canHighlight = words.isNotEmpty && m.diff.isNotEmpty &&
        m.diff.every((int i) => i >= 1 && i <= words.length);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: here
                      ? kGreen.withValues(alpha: 0.12)
                      : kGold.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _label(m.ayah),
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: here ? kGreen : const Color(0xFF8A6A10),
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
              if (here) ...<Widget>[
                const SizedBox(width: 6),
                const Text(
                  'الآية الحالية',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 10,
                    color: Color(0xFF6B6252),
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ],
          ),
          if (words.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: canHighlight
                  ? _highlighted(words, m.diff)
                  : Text(
                      words.join(' '),
                      style: const TextStyle(
                        fontFamily: 'AmiriQuran',
                        fontSize: 18,
                        height: 2.05,
                        color: kInk,
                        decoration: TextDecoration.none,
                      ),
                    ),
            ),
        ],
      ),
    );
  }

  /// النص بتاعنا، والكلمات اللي المصدر نصّ على اختلافها متظلّلة بالذهبي.
  Widget _highlighted(List<String> words, List<int> diff) {
    final Set<int> marked = diff.toSet();
    return RichText(
      textDirection: TextDirection.rtl,
      text: TextSpan(
        style: const TextStyle(
          fontFamily: 'AmiriQuran',
          fontSize: 18,
          height: 2.05,
          color: kInk,
        ),
        children: <InlineSpan>[
          for (int i = 0; i < words.length; i++)
            TextSpan(
              text: '${words[i]} ',
              style: marked.contains(i + 1)
                  ? const TextStyle(
                      backgroundColor: Color(0x33CBA62A),
                      color: Color(0xFF7A5A08),
                      fontWeight: FontWeight.w700,
                    )
                  : null,
            ),
        ],
      ),
    );
  }
}
