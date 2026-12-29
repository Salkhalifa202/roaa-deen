import 'dart:io';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/brand.dart';
import '../../core/capture.dart';
import '../../core/share_card_layer.dart';
import '../../core/strings.dart';
import 'nawawi_content.dart';
import 'nawawi_format.dart';
import 'nawawi_share_card.dart';

/// الأربعين النووية: ٤٢ حديثًا، لكل واحد متنه مشكولًا كما في الصفحة،
/// وتخريج النووي، ومراجعه بأرقامها وطبعاتها، وشرح ابن عثيمين منسوبًا له.
class NawawiScreen extends StatefulWidget {
  const NawawiScreen({super.key, this.content});

  /// يُمرَّر في الاختبارات؛ التطبيق بيقرأ الملف من الأصول.
  final NawawiContent? content;

  @override
  State<NawawiScreen> createState() => _NawawiScreenState();
}

class _NawawiScreenState extends State<NawawiScreen> {
  final GlobalKey _cardKey = GlobalKey();
  NawawiContent? _content;
  NawawiHadith? _shareTarget;

  @override
  void initState() {
    super.initState();
    _content = widget.content;
    if (_content == null) {
      NawawiContent.load().then((NawawiContent loaded) {
        if (mounted) setState(() => _content = loaded);
      }).catchError((Object _) {
        if (mounted) setState(() => _content = NawawiContent.empty);
      });
    }
  }

  Future<void> _share(NawawiHadith hadith) async {
    setState(() => _shareTarget = hadith);
    await WidgetsBinding.instance.endOfFrame;
    final Uint8List bytes = await captureWidget(_cardKey);
    final Directory dir = await getTemporaryDirectory();
    final File file = File('${dir.path}/roaa_nawawi.png');
    await file.writeAsBytes(bytes);
    await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[XFile(file.path)],
        text: '${S.nawawiTitle} · ${Brand.appNameAr}',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final NawawiContent? content = _content;

    return Stack(
      children: <Widget>[
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    S.nawawiTitle,
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    S.nawawiSubtitle,
                    style: textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.7,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: content == null
                  ? const Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : _NawawiList(
                      items: content.hadiths,
                      source: content.source,
                      onShare: _share,
                    ),
            ),
          ],
        ),
        ShareCardLayer(
          boundaryKey: _cardKey,
          child: NawawiShareCard(
            hadith: _shareTarget ??
                const NawawiHadith(
                  n: 1,
                  rawi: '',
                  matn: '',
                  takhrij: '',
                  references: <NawawiReference>[],
                  inTwoSahihs: true,
                  note: '',
                  sharh: '',
                  sharhSource: '',
                  page: '',
                ),
          ),
        ),
      ],
    );
  }
}

class _NawawiList extends StatelessWidget {
  const _NawawiList({
    required this.items,
    required this.source,
    required this.onShare,
  });

  final List<NawawiHadith> items;
  final String source;
  final ValueChanged<NawawiHadith> onShare;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: <Widget>[
        for (final NawawiHadith hadith in items) ...<Widget>[
          Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) => NawawiHadithScreen(
                    hadith: hadith,
                    onShare: () => onShare(hadith),
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.secondary.withValues(
                              alpha: 0.12,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            arabicDigits('${hadith.n}'),
                            style: textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.secondary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            S.nawawiHadithLabel(nawawiOrdinal(hadith.n)),
                            style: textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: S.nawawiShare,
                          onPressed: () => onShare(hadith),
                          icon: Icon(
                            Icons.ios_share_rounded,
                            size: 18,
                            color: theme.colorScheme.secondary,
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 8, top: 2),
                      child: Text(
                        hadith.matn,
                        textDirection: TextDirection.rtl,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 17,
                          height: 1.9,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      hadith.referenceLine,
                      style: textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.secondary,
                        height: 1.5,
                      ),
                    ),
                    if (!hadith.inTwoSahihs)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          S.nawawiOutsideSahihayn,
                          style: textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.5,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        if (source.isNotEmpty)
          Text(
            source,
            style: textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.7,
            ),
          ),
      ],
    );
  }
}

/// صفحة حديث واحد: المتن، وتخريج النووي، والمراجع بطبعاتها، وشرح ابن عثيمين.
class NawawiHadithScreen extends StatelessWidget {
  const NawawiHadithScreen({
    super.key,
    required this.hadith,
    required this.onShare,
  });

  final NawawiHadith hadith;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(S.nawawiHadithLabel(nawawiOrdinal(hadith.n))),
        actions: <Widget>[
          IconButton(
            tooltip: S.nawawiShare,
            onPressed: onShare,
            icon: const Icon(Icons.ios_share_rounded, size: 20),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: <Widget>[
          Text(
            hadith.matn,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 20,
              height: 2.0,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 18),
          _block(
            context,
            title: S.nawawiTakhrijTitle,
            body: hadith.takhrij,
            note: hadith.note,
          ),
          const SizedBox(height: 14),
          _block(
            context,
            title: S.nawawiEditionsTitle,
            body: hadith.referenceLine +
                (hadith.editionLine.isEmpty
                    ? ''
                    : '\n${hadith.editionLine}'),
            note: hadith.inTwoSahihs ? null : S.nawawiOutsideSahihayn,
          ),
          if (hadith.sharh.isNotEmpty) ...<Widget>[
            const SizedBox(height: 14),
            _block(
              context,
              title: S.nawawiSharhTitle,
              body: hadith.sharh,
              footnote: hadith.sharhSource,
            ),
          ],
        ],
      ),
    );
  }

  Widget _block(
    BuildContext context, {
    required String title,
    required String body,
    String? note,
    String? footnote,
  }) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              title,
              style: textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.secondary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              textDirection: TextDirection.rtl,
              style: textTheme.bodyMedium?.copyWith(height: 1.8),
            ),
            if (note != null && note.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                note,
                style: textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.6,
                ),
              ),
            ],
            if (footnote != null && footnote.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                footnote,
                style: textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
