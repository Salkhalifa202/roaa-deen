import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import '../../core/strings.dart';
import '../../theme/royal_ornament.dart';
import '../../theme/app_theme.dart';

/// كارت واحد من متن «المقنع»: عنوان من عندنا، ونص ابن قدامة كما هو، وصفحته.
class SujudCard {
  const SujudCard({
    required this.title,
    required this.text,
    required this.page,
  });

  final String title;
  final String text;
  final int page;

  static SujudCard? fromJson(Map<String, dynamic> json) {
    final String title = (json['title'] as String? ?? '').trim();
    final String text = (json['text'] as String? ?? '').trim();
    final int page = (json['page'] as num?)?.toInt() ?? 0;
    if (title.isEmpty || text.isEmpty || page == 0) return null;
    return SujudCard(title: title, text: text, page: page);
  }
}

/// شاشة سجود السهو: متن «المقنع» لابن قدامة، منقول كما هو مع صفحته.
///
/// المصدر ملك عام (المؤلف ت ٦٢٠هـ)، والطبعة مكتوبة على كل كارت. الشاشة
/// بتقول صريح إن ده متن على مذهب الإمام أحمد، وإن العناوين تقسيم من عندنا.
class SujudSahwScreen extends StatefulWidget {
  const SujudSahwScreen({super.key, this.bundle});

  /// أصل التحميل؛ الاختبارات بتحقن واحد من الملفات.
  final AssetBundle? bundle;

  static const String assetPath = 'assets/data/sujud.json';

  @override
  State<SujudSahwScreen> createState() => _SujudSahwScreenState();
}

class _SujudSahwScreenState extends State<SujudSahwScreen> {
  List<SujudCard>? _cards;
  String _edition = '';
  String _note = '';
  String _madhhab = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final AssetBundle bundle = widget.bundle ?? rootBundle;
      final String raw = await bundle.loadString(SujudSahwScreen.assetPath);
      final Map<String, dynamic> json =
          jsonDecode(raw) as Map<String, dynamic>;
      final Map<String, dynamic> meta =
          (json['meta'] as Map?)?.cast<String, dynamic>() ??
              <String, dynamic>{};
      final List<SujudCard> cards = <SujudCard>[
        for (final dynamic item in json['cards'] as List<dynamic>? ?? <dynamic>[])
          if (SujudCard.fromJson((item as Map).cast<String, dynamic>())
              case final SujudCard card)
            card,
      ];
      if (!mounted) return;
      setState(() {
        _cards = cards;
        _edition = '${meta['book'] ?? ''} — ${meta['edition'] ?? ''}';
        _note = (meta['note'] as String? ?? '').trim();
        _madhhab = (meta['madhhab'] as String? ?? '').trim();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _cards = const <SujudCard>[]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<SujudCard>? cards = _cards;
    if (cards == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (cards.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(S.sujudEmpty, textAlign: TextAlign.center),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: <Widget>[
        if (_madhhab.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                _madhhab,
                style: theme.textTheme.labelSmall?.copyWith(height: 1.7),
              ),
            ),
          ),
        const SizedBox(height: 4),
        // فاصل ذهبي بين المقدمة وبطاقات السجود.
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: RoyalRule(height: 12),
        ),
        const SizedBox(height: 4),
        for (final SujudCard card in cards) ...<Widget>[
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    card.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.secondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    card.text,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: AppTheme.textFont,
                      fontSize: 19,
                      height: 1.9,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${S.sujudSource} · ص ${arabicNumber(card.page)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        if (_note.isNotEmpty)
          Text(
            _note,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.7,
            ),
          ),
        if (_edition.isNotEmpty) ...<Widget>[
          const SizedBox(height: 6),
          Text(
            _edition,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.6,
            ),
          ),
        ],
      ],
    );
  }
}
