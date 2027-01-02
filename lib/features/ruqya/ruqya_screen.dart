import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:material_ui/material_ui.dart';

import '../../core/strings.dart';
import '../../theme/app_theme.dart';

/// موضع رقية واحد: سورة وآياتها، والنص كما هو في مصحف التطبيق.
class RuqyaPassage {
  const RuqyaPassage({
    required this.surahName,
    required this.from,
    required this.to,
    required this.text,
  });

  final String surahName;
  final int from;
  final int to;
  final String text;

  // الأرقام عربية والمدى بـ«إلى»: الشرطة بين رقمين لاتينيين جوه نص عربي
  // بتقلبهم خوارزمية الاتجاه، فـ«1-7» بتطلع «7-1».
  String get reference => from == to
      ? '$surahName · ${_arabicDigits(from)}'
      : '$surahName · ${_arabicDigits(from)} إلى ${_arabicDigits(to)}';
}

String _arabicDigits(int n) {
  const String western = '0123456789';
  const String arabic = '٠١٢٣٤٥٦٧٨٩';
  final StringBuffer out = StringBuffer();
  for (final int c in n.toString().runes) {
    final int i = western.indexOf(String.fromCharCode(c));
    out.write(i >= 0 ? arabic[i] : String.fromCharCode(c));
  }
  return out.toString();
}

/// حديث رقية: المتن كما في الطبعة، مع موضعه فيها.
class RuqyaHadith {
  const RuqyaHadith({
    required this.matn,
    required this.collection,
    required this.volume,
    required this.page,
    required this.number,
  });

  final String matn;
  final String collection;
  final String volume;
  final String page;
  final String number;

  String get reference => '$collection · ج$volume ص$page · حديث $number';
}

/// قسم الرقية الشرعية: آيات من كتاب الله، والأدعية من السنة.
class RuqyaScreen extends StatefulWidget {
  const RuqyaScreen({super.key, this.passages, this.hadiths, this.source});

  final List<RuqyaPassage>? passages;
  final List<RuqyaHadith>? hadiths;
  final String? source;

  @override
  State<RuqyaScreen> createState() => _RuqyaScreenState();
}

class _RuqyaScreenState extends State<RuqyaScreen> {
  List<RuqyaPassage>? _passages;
  List<RuqyaHadith> _hadiths = <RuqyaHadith>[];
  String _source = '';

  static const String assetPath = 'assets/data/ruqya.json';

  @override
  void initState() {
    super.initState();
    if (widget.passages != null) {
      _passages = widget.passages;
      _hadiths = widget.hadiths ?? <RuqyaHadith>[];
      _source = widget.source ?? '';
    } else {
      _load(rootBundle);
    }
  }

  Future<void> _load(AssetBundle bundle) async {
    try {
      final Object? decoded = jsonDecode(await bundle.loadString(assetPath));
      if (decoded is! Map<String, dynamic>) return;
      final List<RuqyaPassage> list = <RuqyaPassage>[];
      final Object? raw = decoded['verses'];
      if (raw is List) {
        for (final Object? item in raw) {
          if (item is! Map) continue;
          list.add(
            RuqyaPassage(
              surahName: item['surah_name'] as String? ?? '',
              from: (item['from'] as num?)?.toInt() ?? 0,
              to: (item['to'] as num?)?.toInt() ?? 0,
              text: (item['text'] as String? ?? '').trim(),
            ),
          );
        }
      }
      final List<RuqyaHadith> hadiths = <RuqyaHadith>[];
      final Object? rawHadith = decoded['hadiths'];
      if (rawHadith is List) {
        for (final Object? item in rawHadith) {
          if (item is! Map) continue;
          hadiths.add(
            RuqyaHadith(
              matn: (item['matn'] as String? ?? '').trim(),
              collection: item['collection'] as String? ?? '',
              volume: item['volume'] as String? ?? '',
              page: item['page'] as String? ?? '',
              number: item['number'] as String? ?? '',
            ),
          );
        }
      }
      if (!mounted) return;
      setState(() {
        _passages = list;
        _hadiths = hadiths;
        _source = decoded['hadith_source'] as String? ??
            decoded['source'] as String? ??
            '';
      });
    } catch (_) {
      if (mounted) setState(() => _passages = <RuqyaPassage>[]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final List<RuqyaPassage>? passages = _passages;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: <Widget>[
          Text(
            S.ruqyaSubtitle,
            style: textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.7,
            ),
          ),
          const SizedBox(height: 14),
          if (passages == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            for (final RuqyaPassage passage in passages) ...<Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        passage.reference,
                        style: textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.secondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        passage.text,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontFamily: AppTheme.longTextFont,
                          // الحركات والرموز (ﷺ و۝) مش كلها في Scheherazade، فـAmiri
                          // احتياطي بيمنع المربع الأسود.
                          fontFamilyFallback: const <String>[AppTheme.textFont],
                          fontSize: 19,
                          height: 2.1,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          if (_hadiths.isNotEmpty) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              S.ruqyaSunnahTitle,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            for (final RuqyaHadith hadith in _hadiths) ...<Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        hadith.matn,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontFamily: AppTheme.longTextFont,
                          // الحركات والرموز (ﷺ و۝) مش كلها في Scheherazade، فـAmiri
                          // احتياطي بيمنع المربع الأسود.
                          fontFamilyFallback: const <String>[AppTheme.textFont],
                          fontSize: 18,
                          height: 2.1,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        hadith.reference,
                        style: textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ],
          if (_source.isNotEmpty) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              _source,
              style: textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.7,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
