import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:material_ui/material_ui.dart';

import '../../core/strings.dart';
import '../../core/arabic_digits.dart';
import '../../theme/app_theme.dart';
import '../../theme/royal_ornament.dart';
import '../../widgets/row_chevron.dart';

/// اسم واحد من أسماء الله الحسنى مع شرحه.
class AsmaName {
  const AsmaName({
    required this.name,
    required this.text,
    required this.pageFrom,
    required this.pageTo,
    this.related = '',
    this.verse = '',
    this.tafsir = 'السعدي',
  });

  final String name;

  /// أسماء ذكرها المؤلّف مع الاسم في نفس العنوان (مثل «الواحد الأحد»).
  final String related;

  /// الآية اللي اتنقل منها الشرح، زي «57:3»، لو الشرح من تفسير آية.
  final String verse;

  /// مصدر الشرح: «السعدي» أو «الميسر».
  final String tafsir;

  String get attribution {
    final String page = pageLine;
    if (tafsir == 'الميسر') {
      return page.isEmpty
          ? 'من التفسير الميسر، مجمع الملك فهد'
          : 'من التفسير الميسر، مجمع الملك فهد، $page';
    }
    if (tafsir == 'القحطاني') {
      return page.isEmpty
          ? 'من كتاب شرح أسماء الله الحسنى للشيخ سعيد بن علي بن وهف القحطاني.'
          : 'من كتاب شرح أسماء الله الحسنى للشيخ سعيد بن علي بن وهف القحطاني، $page.';
    }
    if (tafsir == 'القرطبي') {
      return 'من تفسير القرطبي، الآية $verse';
    }
    if (tafsir == 'ابن كثير') {
      return 'من تفسير ابن كثير، الآية $verse';
    }
    final String base = page.isEmpty
        ? 'من كلام الشيخ عبد الرحمن السعدي، نقله عبيد العبيد في تفسير أسماء الله الحسنى.'
        : 'من كلام الشيخ عبد الرحمن السعدي، نقله عبيد العبيد في تفسير أسماء الله الحسنى، $page.';
    // لما الشيخ يشرح أكتر من اسم في موضع واحد، البطاقة تقول كده بدل ما القارئ
    // يفتكر إن الشرح اتكرر بالغلط.
    return related.isEmpty ? base : '$base يشرحها الشيخ معًا في موضع واحد.';
  }
  final String text;
  final String pageFrom;
  final String pageTo;

  bool get hasText => text.trim().isNotEmpty;

  // أرقام الصفحات في ملف الأصول لاتينية، والشاشة كلها بأرقام عربية.
  String get pageLine => pageFrom.isEmpty
      ? ''
      : (pageTo.isEmpty || pageTo == pageFrom
          ? 'ص${arabicDigits(pageFrom)}'
          : 'ص${arabicDigits(pageFrom)}-${arabicDigits(pageTo)}');
}

/// بيانات القسم: الأسماء ونصّها من كتاب واحد مسمّى.
class AsmaData {
  const AsmaData({
    required this.source,
    required this.compiler,
    required this.publisher,
    required this.url,
    required this.virtue,
    required this.names,
    this.extra = '',
  });

  final String source;
  final String compiler;
  final String publisher;
  final String url;
  final String virtue;
  final List<AsmaName> names;

  /// سطر إضافي لمصدر ثانٍ، لو فيه أسماء اتنقلت من كتاب تاني.
  final String extra;

  static const String assetPath = 'assets/data/asma.json';

  static Future<AsmaData> load(AssetBundle bundle) async {
    final Object? decoded = jsonDecode(await bundle.loadString(assetPath));
    if (decoded is! Map<String, dynamic>) {
      return const AsmaData(
        source: '',
        compiler: '',
        publisher: '',
        url: '',
        virtue: '',
        names: <AsmaName>[],
      );
    }
    final List<AsmaName> names = <AsmaName>[];
    final Object? raw = decoded['names'];
    if (raw is List) {
      for (final Object? item in raw) {
        if (item is! Map) continue;
        names.add(
          AsmaName(
            name: (item['name'] as String? ?? '').trim(),
            text: (item['text'] as String? ?? '').trim(),
            pageFrom: (item['page_from'] as String? ?? '').trim(),
            pageTo: (item['page_to'] as String? ?? '').trim(),
            related: (item['related'] as String? ?? '').trim(),
            verse: (item['verse'] as String? ?? '').trim(),
            tafsir: (item['tafsir'] as String? ?? 'السعدي').trim(),
          ),
        );
      }
    }
    return AsmaData(
      source: decoded['source'] as String? ?? '',
      compiler: decoded['compiler'] as String? ?? '',
      publisher: decoded['publisher'] as String? ?? '',
      url: decoded['url'] as String? ?? '',
      virtue: decoded['virtue'] as String? ?? '',
      names: names,
      extra: decoded['extra'] as String? ?? '',
    );
  }
}

/// قسم أسماء الله الحسنى: بطاقات ذهبية، والشرح الكامل عند الضغط.
class AsmaScreen extends StatefulWidget {
  const AsmaScreen({super.key, this.data});

  final AsmaData? data;

  @override
  State<AsmaScreen> createState() => _AsmaScreenState();
}

class _AsmaScreenState extends State<AsmaScreen> {
  AsmaData? _data;

  @override
  void initState() {
    super.initState();
    _data = widget.data;
    if (_data == null) {
      AsmaData.load(rootBundle).then((AsmaData value) {
        if (mounted) setState(() => _data = value);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final AsmaData? data = _data;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: <Widget>[
          Text(
            S.asmaSubtitle,
            style: textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.7,
            ),
          ),
          const SizedBox(height: 14),
          if (data == null)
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
          else ...<Widget>[
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Text(
                  data.virtue,
                  // الحديث فيه ﷺ (U+FDFA) وCairo مش شايله، فبيطلع مربع فاضي.
                  // Amiri شايله، فالسطر ده بخط النصوص.
                  style: textTheme.bodySmall?.copyWith(
                    fontFamily: AppTheme.textFont,
                    height: 1.9,
                    fontSize: (textTheme.bodySmall?.fontSize ?? 12) + 2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            // فاصل ذهبي بين فضل الأسماء وقائمة الأسماء.
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: RoyalRule(height: 12),
            ),
            const SizedBox(height: 8),
            for (final AsmaName name in data.names) ...<Widget>[
              _NameCard(
                name: name,
                onTap: () => _open(name, data),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 6),
            Text(
              data.extra.isEmpty
                  ? '${data.source}: ${data.compiler}\n${data.publisher}\n${data.url}'
                  : '${data.source}: ${data.compiler}\n${data.publisher}\n${data.url}\n${data.extra}',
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

  Future<void> _open(AsmaName name, AsmaData data) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext context) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.82,
        ),
        child: AsmaDetailSheet(name: name, data: data),
      ),
    );
  }
}

class _NameCard extends StatelessWidget {
  const _NameCard({required this.name, required this.onTap});

  final AsmaName name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      name.name,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                  ),
                  if (name.hasText)
                    RowChevron(
                      size: 18,
                      color: theme.colorScheme.secondary,
                    ),
                ],
              ),
              if (name.related.isNotEmpty) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  name.related,
                  style: textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (name.hasText) ...<Widget>[
                const SizedBox(height: 6),
                Text(
                  name.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(height: 1.8),
                ),
              ] else ...<Widget>[
                const SizedBox(height: 6),
                Text(
                  S.asmaNoText,
                  style: textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// الشرح الكامل لاسم واحد، مع سطر النسبة والصفحة.
class AsmaDetailSheet extends StatelessWidget {
  const AsmaDetailSheet({super.key, required this.name, required this.data});

  final AsmaName name;
  final AsmaData data;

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
            Text(
              name.name,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.secondary,
              ),
            ),
            if (name.related.isNotEmpty) ...<Widget>[
              const SizedBox(height: 2),
              Text(
                name.related,
                style: textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              name.attribution,
              style: textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.7,
              ),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      name.hasText ? name.text : S.asmaNoText,
                      style: TextStyle(
                        fontFamily: AppTheme.uiFont,
                        fontSize: 14,
                        height: 1.95,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    if (name.verse.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 10),
                      Text(
                        S.asmaVerse(name.verse),
                        style: textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.secondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
