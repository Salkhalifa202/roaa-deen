import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import '../../core/strings.dart';
import '../../theme/app_theme.dart';

/// سنة واحدة: اسم من عندنا، ونص الحديث كما في المطبوع، ورقمه وصفحته وطبعته.
class Sunnah {
  const Sunnah({
    required this.title,
    required this.matn,
    required this.collection,
    required this.edition,
    required this.number,
    required this.volume,
    required this.page,
  });

  final String title;
  final String matn;
  final String collection;
  final String edition;
  final String number;
  final int volume;
  final int page;

  static Sunnah? fromJson(Map<String, dynamic> json) {
    final String title = (json['title'] as String? ?? '').trim();
    final String matn = (json['matn'] as String? ?? '').trim();
    final String number = (json['number'] as String? ?? '').trim();
    if (title.isEmpty || matn.isEmpty || number.isEmpty) return null;
    return Sunnah(
      title: title,
      matn: matn,
      collection: (json['collection'] as String? ?? '').trim(),
      edition: (json['edition'] as String? ?? '').trim(),
      number: number,
      volume: (json['volume'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 0,
    );
  }

  /// سطر المصدر: «صحيح البخاري · ج١ ص٥٨ · حديث ٢٤٥».
  String get reference =>
      '$collection · ج${arabicNumber(volume)} ص${arabicNumber(page)} · '
      '${S.sunanHadithWord} ${arabicDigits(number)}';
}

/// السنن المهجورة: سنن يومية بنصوصها من صحيح البخاري، برقم كل حديث وطبعته.
class SunanScreen extends StatefulWidget {
  const SunanScreen({super.key, this.bundle});

  final AssetBundle? bundle;

  static const String assetPath = 'assets/data/sunan.json';

  @override
  State<SunanScreen> createState() => _SunanScreenState();
}

class _SunanScreenState extends State<SunanScreen> {
  List<Sunnah>? _items;
  String _note = '';
  String _edition = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final AssetBundle bundle = widget.bundle ?? rootBundle;
      final Map<String, dynamic> json =
          jsonDecode(await bundle.loadString(SunanScreen.assetPath))
              as Map<String, dynamic>;
      final Map<String, dynamic> meta =
          (json['meta'] as Map?)?.cast<String, dynamic>() ??
              <String, dynamic>{};
      final List<Sunnah> items = <Sunnah>[
        for (final dynamic raw in json['items'] as List<dynamic>? ?? <dynamic>[])
          if (Sunnah.fromJson((raw as Map).cast<String, dynamic>())
              case final Sunnah item)
            item,
      ];
      if (!mounted) return;
      setState(() {
        _items = items;
        _note = (meta['note'] as String? ?? '').trim();
        _edition = (meta['edition'] as String? ?? '').trim();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _items = const <Sunnah>[]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<Sunnah>? items = _items;
    if (items == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(S.sunanEmpty, textAlign: TextAlign.center),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: <Widget>[
        for (final Sunnah item in items) ...<Widget>[
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    item.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.secondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.matn,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: AppTheme.longTextFont,
                      // الحركات والرموز (ﷺ و۝) مش كلها في Scheherazade، فـAmiri
                      // احتياطي بيمنع المربع الأسود.
                      fontFamilyFallback: const <String>[AppTheme.textFont],
                      fontSize: 19,
                      height: 1.95,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.reference,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.edition,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.5,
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
