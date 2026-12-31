import 'dart:io';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/brand.dart';
import '../../core/capture.dart';
import '../../core/share_card_layer.dart';
import '../../core/strings.dart';
import 'occasion_share_card.dart';
import '../../theme/royal_ornament.dart';
import 'occasions_content.dart';

/// قسم بطاقات المناسبات: الجمعة، رمضان، والعيدين. كل مناسبة بكارت ذهبي
/// بيتشارك زي ما هو، وفيه آية من كتاب الله وحديث من الصحيحين بموضعهما.
class OccasionsScreen extends StatefulWidget {
  const OccasionsScreen({super.key, this.content});

  /// يُمرَّر في الاختبارات؛ التطبيق بيقرأ الملف من الأصول.
  final OccasionsContent? content;

  @override
  State<OccasionsScreen> createState() => _OccasionsScreenState();
}

class _OccasionsScreenState extends State<OccasionsScreen> {
  final Map<String, GlobalKey> _keys = <String, GlobalKey>{};
  OccasionsContent? _content;

  @override
  void initState() {
    super.initState();
    _content = widget.content;
    if (_content == null) {
      OccasionsContent.load().then((OccasionsContent loaded) {
        if (mounted) setState(() => _content = loaded);
      }).catchError((Object _) {
        if (mounted) {
          setState(() {
            _content = const OccasionsContent(
              occasions: <Occasion>[],
              source: '',
            );
          });
        }
      });
    }
  }

  GlobalKey _keyFor(String id) =>
      _keys.putIfAbsent(id, () => GlobalKey());

  Future<void> _share(Occasion occasion) async {
    final Uint8List bytes = await captureWidget(_keyFor(occasion.id));
    final Directory dir = await getTemporaryDirectory();
    final File file = File('${dir.path}/roaa_occasion_${occasion.id}.png');
    await file.writeAsBytes(bytes);
    await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[XFile(file.path)],
        text: '${occasion.title} · ${Brand.appNameAr}',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final OccasionsContent? content = _content;
    final List<Occasion> occasions = content?.occasions ?? <Occasion>[];

    return SafeArea(
      child: Stack(
        children: <Widget>[
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: <Widget>[
              Text(
                S.occasionsSubtitle,
                style: textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 6),
              // فاصل ذهبي بين المقدمة وقائمة المناسبات.
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: RoyalRule(height: 12),
              ),
              const SizedBox(height: 6),
              if (content == null)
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
                for (final Occasion occasion in occasions) ...<Widget>[
                  _OccasionTile(
                    occasion: occasion,
                    onShare: () => _share(occasion),
                  ),
                  const SizedBox(height: 12),
                ],
              if (content != null && content.source.isNotEmpty) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  content.source,
                  style: textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.7,
                  ),
                ),
              ],
            ],
          ),
          for (final Occasion occasion in occasions)
            ShareCardLayer(
              boundaryKey: _keyFor(occasion.id),
              child: OccasionShareCard(occasion: occasion),
            ),
        ],
      ),
    );
  }
}

class _OccasionTile extends StatelessWidget {
  const _OccasionTile({required this.occasion, required this.onShare});

  final Occasion occasion;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: theme.colorScheme.secondary.withValues(alpha: 0.4),
          ),
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: <Color>[
              theme.colorScheme.secondary.withValues(alpha: 0.14),
              theme.colorScheme.surface,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      occasion.kicker,
                      style: textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      occasion.title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      occasion.verse.reference,
                      style: textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: S.dailyShare,
                onPressed: onShare,
                icon: Icon(
                  Icons.ios_share_rounded,
                  size: 20,
                  color: theme.colorScheme.secondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
