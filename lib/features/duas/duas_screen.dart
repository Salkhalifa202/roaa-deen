import 'dart:io';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/brand.dart';
import '../../core/capture.dart';
import '../../core/share_card_layer.dart';
import '../../core/strings.dart';
import '../daily/daily_content.dart';
import 'dua_share_card.dart';
import 'duas_content.dart';

/// جوامع الدعاء: تبويبان — أدعية القرآن، والأدعية النبوية الجامعة من
/// الصحيحين. التبويبان منفصلان: كل واحد بياخد نصه من مصدره.
class DuasScreen extends StatefulWidget {
  const DuasScreen({super.key, this.content});

  /// يُمرَّر في الاختبارات؛ التطبيق بيقرأ الملف من الأصول.
  final DuasContent? content;

  @override
  State<DuasScreen> createState() => _DuasScreenState();
}

class _DuasScreenState extends State<DuasScreen> {
  final GlobalKey _cardKey = GlobalKey();
  DuasContent? _content;
  DailyVerse? _shareVerse;
  DailyHadith? _shareHadith;

  @override
  void initState() {
    super.initState();
    _content = widget.content;
    if (_content == null) {
      DuasContent.load().then((DuasContent loaded) {
        if (mounted) setState(() => _content = loaded);
      }).catchError((Object _) {
        if (mounted) {
          setState(() {
            _content = const DuasContent(
              quran: <DailyVerse>[],
              sunnah: <DailyHadith>[],
              source: '',
            );
          });
        }
      });
    }
  }

  /// بيحط الدعاء المطلوب في الكارت المخفي، بيستنى الشجرة ترسمه، وبعدها
  /// بيصوّره — عشان الكارت يتصوّر بعد ما يبقى على الشاشة فعلًا.
  Future<void> _share({DailyVerse? verse, DailyHadith? hadith}) async {
    setState(() {
      _shareVerse = verse;
      _shareHadith = hadith;
    });
    await WidgetsBinding.instance.endOfFrame;
    final Uint8List bytes = await captureWidget(_cardKey);
    final Directory dir = await getTemporaryDirectory();
    final File file = File('${dir.path}/roaa_dua.png');
    await file.writeAsBytes(bytes);
    await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[XFile(file.path)],
        text: '${S.duasTitle} · ${Brand.appNameAr}',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final DuasContent? content = _content;

    return DefaultTabController(
      length: 2,
      child: Stack(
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
                      S.duasTitle,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      S.duasSubtitle,
                      style: textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.7,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              TabBar(
                labelColor: theme.colorScheme.secondary,
                unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                indicatorColor: theme.colorScheme.secondary,
                tabs: const <Widget>[
                  Tab(text: S.duasQuranTab),
                  Tab(text: S.duasSunnahTab),
                ],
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
                    : TabBarView(
                        children: <Widget>[
                          _QuranList(
                            items: content.quran,
                            source: content.source,
                            onShare: (DailyVerse v) => _share(verse: v),
                          ),
                          _SunnahList(
                            items: content.sunnah,
                            source: content.source,
                            onShare: (DailyHadith h) => _share(hadith: h),
                          ),
                        ],
                      ),
              ),
            ],
          ),
          ShareCardLayer(
            boundaryKey: _cardKey,
            child: DuaShareCard(verse: _shareVerse, hadith: _shareHadith),
          ),
        ],
      ),
    );
  }
}

class _QuranList extends StatelessWidget {
  const _QuranList({
    required this.items,
    required this.source,
    required this.onShare,
  });

  final List<DailyVerse> items;
  final String source;
  final ValueChanged<DailyVerse> onShare;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: <Widget>[
        for (final DailyVerse verse in items) ...<Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Text(
                        verse.reference,
                        style: textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.secondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: S.dailyShare,
                        onPressed: () => onShare(verse),
                        icon: Icon(
                          Icons.ios_share_rounded,
                          size: 18,
                          color: theme.colorScheme.secondary,
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(
                      verse.text,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'AmiriQuran',
                        fontSize: 19,
                        height: 2.1,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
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

class _SunnahList extends StatelessWidget {
  const _SunnahList({
    required this.items,
    required this.source,
    required this.onShare,
  });

  final List<DailyHadith> items;
  final String source;
  final ValueChanged<DailyHadith> onShare;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: <Widget>[
        for (final DailyHadith hadith in items) ...<Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          hadith.reference,
                          style: textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.6,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: S.dailyShare,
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
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(
                      hadith.matn,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 18,
                        height: 2.0,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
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
