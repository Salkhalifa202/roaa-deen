import 'dart:io';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/brand.dart';
import '../../core/capture.dart';
import '../../core/share_card_layer.dart';
import '../../core/strings.dart';
import '../../theme/app_theme.dart';
import 'daily_content.dart';
import 'daily_share_card.dart';

/// كارت «آية وحديث اليوم» في الرئيسية: آية من كتاب الله وحديث من الصحيحين،
/// بيتغيّروا مع اليوم، وفيه زر مشاركة بيصوّر الكارت الذهبي ويبعته.
class DailyCard extends StatefulWidget {
  const DailyCard({super.key, this.content, this.now});

  /// يُمرَّر في الاختبارات؛ التطبيق بيقرأ الملف من الأصول.
  final DailyContent? content;

  /// وقت ثابت في الاختبارات عشان الصورة ما تتغيّرش مع الساعة.
  final DateTime? now;

  @override
  State<DailyCard> createState() => _DailyCardState();
}

class _DailyCardState extends State<DailyCard> {
  final GlobalKey _cardKey = GlobalKey();
  DailyContent? _content;

  @override
  void initState() {
    super.initState();
    _content = widget.content;
    if (_content == null) {
      DailyContent.load().then((DailyContent loaded) {
        if (mounted) setState(() => _content = loaded);
      }).catchError((Object _) {
        if (mounted) {
          setState(() {
            _content = const DailyContent(
              verses: <DailyVerse>[],
              hadiths: <DailyHadith>[],
              source: '',
            );
          });
        }
      });
    }
  }

  DateTime get _day => widget.now ?? DateTime.now();

  Future<void> _share() async {
    final Uint8List bytes = await captureWidget(_cardKey);
    final Directory dir = await getTemporaryDirectory();
    final File file = File('${dir.path}/roaa_daily.png');
    await file.writeAsBytes(bytes);
    await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[XFile(file.path)],
        text: '${S.dailyTitle} · ${Brand.appNameAr}',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final DailyContent? content = _content;
    final DailyVerse? verse = content?.verseFor(_day);
    final DailyHadith? hadith = content?.hadithFor(_day);

    if (content == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 26),
          child: Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
      );
    }

    return Stack(
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.auto_stories_rounded,
                      size: 20,
                      color: theme.colorScheme.secondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      S.dailyTitle,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: S.dailyShare,
                      onPressed: _share,
                      icon: Icon(
                        Icons.ios_share_rounded,
                        size: 20,
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                  ],
                ),
                if (verse != null) ...<Widget>[
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(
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
                        const SizedBox(height: 8),
                        Text(
                          verse.reference,
                          textAlign: TextAlign.center,
                          style: textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.secondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (verse != null && hadith != null)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Divider(height: 1),
                  ),
                if (hadith != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(
                          hadith.matn,
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppTheme.textFont,
                            fontSize: 18,
                            height: 2.0,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          hadith.reference,
                          textAlign: TextAlign.center,
                          style: textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.7,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        ShareCardLayer(
          boundaryKey: _cardKey,
          child: DailyShareCard(verse: verse, hadith: hadith),
        ),
      ],
    );
  }
}
