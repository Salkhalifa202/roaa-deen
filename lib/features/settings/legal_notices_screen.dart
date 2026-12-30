import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../../core/strings.dart';

/// شاشة التراخيص وإشعارات المصادر.
///
/// النص نفسه محفوظ في `assets/data/credits_legal.txt` وجوّه نص رخصة MIT
/// كامل لحصن المسلم: شرط الرخصة إن الإشعار يسافر مع النسخ، فلازم يكون
/// جوه التطبيق مش في المستودع بس.
class LegalNoticesScreen extends StatefulWidget {
  const LegalNoticesScreen({super.key, this.bundle});

  final AssetBundle? bundle;

  static const String assetPath = 'assets/data/credits_legal.txt';

  @override
  State<LegalNoticesScreen> createState() => _LegalNoticesScreenState();
}

class _LegalNoticesScreenState extends State<LegalNoticesScreen> {
  late final Future<String> _text = _load();

  Future<String> _load() async {
    final AssetBundle bundle = widget.bundle ?? rootBundle;
    return bundle.loadString(LegalNoticesScreen.assetPath);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return FutureBuilder<String>(
      future: _text,
      builder: (BuildContext context, AsyncSnapshot<String> snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text(S.legalLoadFailed));
        }
        final String? text = snapshot.data;
        if (text == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: <Widget>[
            SelectableText(
              text,
              style: theme.textTheme.bodySmall?.copyWith(height: 1.8),
            ),
          ],
        );
      },
    );
  }
}
