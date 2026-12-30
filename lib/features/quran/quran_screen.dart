import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/strings.dart';
import '../../theme/app_theme.dart';
import 'quran_audio_player.dart';
import 'quran_audio_source.dart';
import 'quran_downloads.dart';
import 'quran_downloads_screen.dart';
import 'quran_repository.dart';
import 'quran_search.dart';
import 'quran_search_screen.dart';
import 'reciters.dart';
import 'driving_mode_screen.dart';
import 'quran_navigation.dart';
import 'quran_recent.dart';
import 'surah_reader_screen.dart';
import '../../widgets/row_chevron.dart';
import '../../core/arabic_digits.dart';
import '../../core/storage.dart';

/// تبويب القرآن: فهرس السور، متابعة القراءة، سطر المصدر والرخصة، والاستماع
/// والتنزيل للتلاوات من MP3Quran.
class QuranScreen extends StatefulWidget {
  const QuranScreen({
    super.key,
    this.downloads,
    this.player,
    this.repository,
    this.offlineSurahs,
  });

  /// حقن للاختبارات: مستودع ومدير تنزيل ومشغّل مزيّفين بدل الحقيقيين.
  final QuranDownloads? downloads;
  final QuranPlayer? player;
  final QuranRepository? repository;

  /// للسور المتنزّلة، يُحقن في الاختبارات بدل قراءة المجلد.
  final Set<int>? offlineSurahs;

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  late final QuranRepository _repository =
      widget.repository ?? QuranRepository.instance;
  late final QuranSearch _search = QuranSearch(_repository);
  final Mp3QuranApi _api = Mp3QuranApi();

  bool _loading = true;
  bool _showJuz = false;
  bool _showRubs = false;
  bool _showHizbs = false;
  QuranNavigation? _nav;
  List<JuzStart> _juzs = const <JuzStart>[];

  QuranDownloads? _downloads;
  QuranPlayer? _player;
  QuranRecitation _recitation = quranReciters.first.recitations.first;
  Set<int> _offline = <int>{};
  static const String _starKey = 'quran.reciters.stars';
  final Set<String> _starred = <String>{};

  /// القرّاء المفضّلين: رموز التلاوات اللي المستخدم نجّمها.
  void _loadStars() {
    final String? raw = AppStorage.getString(_starKey);
    if (raw == null) return;
    _starred
      ..clear()
      ..addAll(raw.split(',').where((String code) => code.isNotEmpty));
  }

  Future<void> _toggleStar(
    String code,
    void Function(void Function()) refresh,
  ) async {
    if (!_starred.remove(code)) _starred.add(code);
    await AppStorage.setString(_starKey, _starred.join(','));
    refresh(() {});
    if (mounted) setState(() {});
  }

  String get _reciterName {
    for (final QuranReciter reciter in quranReciters) {
      for (final QuranRecitation recitation in reciter.recitations) {
        if (recitation.code == _recitation.code) return reciter.name;
      }
    }
    return quranReciters.first.name;
  }

  @override
  void initState() {
    super.initState();
    _recent = QuranRecent.load();
    _loadStars();
    _load();
  }

  Future<void> _load() async {
    await _repository.load();
    final List<JuzStart> juzs = await _search.juzStarts();
    if (!mounted) return;
    // الفهرس بيتعرض أول ما النص يتحمّل، وإعداد الصوت بييجي بعده: قراءة
    // مجلد التنزيلات ما بتعطّلش الشاشة.
    QuranNavigation? nav;
    try {
      nav = await QuranNavigation.load();
    } catch (_) {
      nav = null;
    }
    if (!mounted) return;
    setState(() {
      _nav = nav;
      _juzs = juzs;
      _downloads = widget.downloads;
      _player = widget.player;
      _loading = false;
    });

    QuranDownloads? downloads = widget.downloads;
    QuranPlayer? player = widget.player;
    Set<int> offline = widget.offlineSurahs ?? <int>{};
    try {
      if (downloads == null) {
        final QuranAudioStorage storage = await openQuranAudioStorage();
        downloads = QuranDownloads(source: _api, storage: storage);
        player ??= QuranAudioPlayer(source: _api, downloads: downloads);
      }
      downloads.addListener(_onDownloads);
      player?.addListener(_onPlayer);
      if (widget.offlineSurahs == null) {
        offline = await downloads.storage.downloadedSurahs(_recitation.code);
      }
    } catch (_) {
      // لو التخزين أو المشغّل مش متاحين، الفهرس لسه بيشتغل وأزرار الصوت
      // بتظهر معطّلة بدل ما الشاشة تقع.
      downloads = null;
      player = null;
    }
    if (!mounted) return;
    setState(() {
      _downloads = downloads;
      _player = player;
      _offline = offline;
    });
  }

  @override
  void dispose() {
    _downloads?.removeListener(_onDownloads);
    _player?.removeListener(_onPlayer);
    _player?.dispose();
    _downloads?.dispose();
    super.dispose();
  }

  void _onDownloads() {
    if (mounted) setState(() {});
  }

  void _onPlayer() {
    if (mounted) setState(() {});
  }

  Future<void> _refreshOffline() async {
    final QuranDownloads? downloads = _downloads;
    if (downloads == null) return;
    final Set<int> offline =
        await downloads.storage.downloadedSurahs(_recitation.code);
    if (mounted) setState(() => _offline = offline);
  }

  List<QuranPosition> _recent = const <QuranPosition>[];

  /// كارت «آخر المواضع»: آخر خمسة مواضع قراءة بتاريخ كل واحد.
  Widget _recentCard(ThemeData theme, TextTheme textTheme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.history_rounded,
                  size: 18,
                  color: theme.colorScheme.secondary,
                ),
                const SizedBox(width: 8),
                Text(
                  S.quranRecentTitle,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            for (final QuranPosition pos in _recent)
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _open(pos.surah, ayah: pos.ayah),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          '${_repository.surah(pos.surah)?.meta.name ?? ''}'
                          ' · ${S.ayahWord} ${pos.ayah}',
                          style: textTheme.bodyMedium?.copyWith(
                            height: 1.5,
                          ),
                        ),
                      ),
                      Text(
                        _shortDate(pos.at),
                        style: textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _shortDate(DateTime d) =>
      '${d.day}/${d.month}/${d.year}';

  Future<void> _open(int surah, {int? ayah}) async {
    await QuranRecent.record(
      surah: surah,
      ayah: ayah ?? 1,
      now: DateTime.now(),
    );
    if (!mounted) return;
    setState(() => _recent = QuranRecent.load());
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SurahReaderScreen(
          repository: _repository,
          surahIndex: surah,
          initialAyah: ayah,
          audioOffline: _offline.contains(surah),
          player: _player,
          recitation: _recitation,
          reciterName: _reciterName,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _togglePlay(SurahMeta meta) async {
    final QuranPlayer? player = _player;
    if (player == null) return;
    await player.play(
      _recitation.code,
      meta.index,
      surahName: meta.name,
      reciterName: _reciterName,
    );
  }

  /// تفاصيل الحجم قبل ما المستخدم يلتزم: من الـ API، وبعده HEAD، ولو الاتنين
  /// مش متاحين بنقول الحجم غير معروف ونعرض المدة اللي عندنا.
  Future<void> _confirmDownload(SurahMeta meta) async {
    final QuranDownloads? downloads = _downloads;
    if (downloads == null) return;
    int? bytes;
    int? durationMs;
    try {
      final SurahAudioFile file =
          await _api.surahFile(_recitation.code, meta.index);
      durationMs = file.durationMs;
      bytes = file.bytes ?? await _api.remoteSize(file.url);
    } catch (_) {
      bytes = null;
    }
    if (!mounted) return;

    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text('${S.quranDownloadTitle} — ${meta.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('$_reciterName · ${_recitation.label}'),
            const SizedBox(height: 10),
            Text('${S.quranSize}: ${formatAudioBytes(bytes)}'),
            if (bytes == null && durationMs != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${S.quranDurationLabel}: '
                  '${formatAudioTime(Duration(milliseconds: durationMs))}',
                ),
              ),
            if (bytes != null && bytes > 20 * 1024 * 1024)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.data_usage_rounded,
                      size: 14,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        S.quranLargeFileHint(formatAudioBytes(bytes)),
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            Text(
              S.quranOfflineHint,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(S.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(S.quranDownloadAction),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await downloads.start(_recitation.code, meta.index);
    await _refreshOffline();
  }

  Future<void> _confirmDelete(SurahMeta meta) async {
    final QuranDownloads? downloads = _downloads;
    if (downloads == null) return;
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text(S.quranDeleteDownloadTitle),
        content: Text('سورة ${meta.name}\n${S.quranDeleteDownloadBody}'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(S.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(S.quranDeleteAction),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await downloads.delete(_recitation.code, meta.index);
    await _refreshOffline();
  }

  Future<void> _pickRecitation() async {
    final QuranRecitation? picked = await showModalBottomSheet<QuranRecitation>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (BuildContext context) {
        final ThemeData theme = Theme.of(context);
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          maxChildSize: 0.92,
          builder: (BuildContext context, ScrollController controller) =>
              StatefulBuilder(
            builder: (
              BuildContext context,
              void Function(void Function()) refresh,
            ) {
              final List<QuranRecitation> starred = <QuranRecitation>[
                for (final QuranReciter reciter in quranReciters)
                  for (final QuranRecitation recitation in reciter.recitations)
                    if (_starred.contains(recitation.code)) recitation,
              ];
              return ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: <Widget>[
                  Text(
                    S.quranChooseReciter,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (starred.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: theme.colorScheme.secondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          S.quranStarred,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.secondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    for (final QuranRecitation recitation in starred)
                      _reciterTile(recitation, refresh),
                    const Divider(height: 24),
                  ],
                  const SizedBox(height: 12),
                  for (final QuranReciter reciter in quranReciters) ...<Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 10, bottom: 2),
                      child: Text(
                        reciter.name,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.secondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    for (final QuranRecitation recitation in reciter.recitations)
                      _reciterTile(recitation, refresh),
                  ],
                ],
              );
            },
          ),
        );
      },
    );
    if (picked == null || picked.code == _recitation.code) return;
    await _player?.stop();
    final Set<int> offline =
        await _downloads?.storage.downloadedSurahs(picked.code) ?? <int>{};
    if (!mounted) return;
    setState(() {
      _recitation = picked;
      _offline = offline;
    });
  }

  /// صف تلاوة في قائمة القرّاء، ومعاه نجمة المفضّلة.
  Widget _reciterTile(
    QuranRecitation recitation,
    void Function(void Function()) refresh,
  ) {
    final ThemeData theme = Theme.of(context);
    final bool starred = _starred.contains(recitation.code);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      title: Text(recitation.label),
      subtitle: Text('${arabicNumber(recitation.surahCount)} سورة'),
      leading: IconButton(
        tooltip: starred ? S.quranStarRemove : S.quranStarAdd,
        visualDensity: VisualDensity.compact,
        icon: Icon(
          starred ? Icons.star_rounded : Icons.star_border_rounded,
          size: 20,
          color: starred
              ? theme.colorScheme.secondary
              : theme.colorScheme.onSurfaceVariant,
        ),
        onPressed: () => _toggleStar(recitation.code, refresh),
      ),
      trailing: recitation.code == _recitation.code
          ? Icon(
              Icons.check_circle_rounded,
              color: theme.colorScheme.secondary,
              size: 20,
            )
          : null,
      onTap: () => Navigator.of(context).pop(recitation),
    );
  }

  Future<void> _showCredits() async {
    final String text =
        await rootBundle.loadString('assets/data/credits_audio.txt');
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text(S.quranCreditsTitle),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: SelectableText(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    height: 1.6,
                  ),
            ),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => launchUrl(
              Uri.parse(mp3quranRightsUrl),
              mode: LaunchMode.externalApplication,
            ),
            child: const Text('صفحة الحقوق'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(S.ok),
          ),
        ],
      ),
    );
  }

  /// أيقونة التنزيلات: سهم بحجم بصري زي أيقونة البحث، وشارة صغيرة (تلتين
  /// الأيقونة على الأكثر) بحلقة بلون السطح عشان ما تلتحمش بالسهم.
  Widget _downloadsIcon(ThemeData theme) {
    final int count = _offline.length;
    return SizedBox(
      width: 34,
      height: 34,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: <Widget>[
          const Icon(Icons.download_rounded, size: 26),
          if (count > 0)
            PositionedDirectional(
              top: 0,
              start: -2,
              child: Container(
                constraints: const BoxConstraints(minWidth: 13, minHeight: 13),
                padding: const EdgeInsets.symmetric(horizontal: 2),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondary,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: theme.colorScheme.surface,
                    width: 2,
                  ),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 8.5,
                    height: 1.0,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSecondary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _surahActions(SurahMeta meta) {
    final QuranDownloads? downloads = _downloads;
    final QuranPlayer? player = _player;
    final SurahDownload? task =
        downloads?.taskFor(_recitation.code, meta.index);
    final bool downloading =
        task?.state == SurahDownloadState.downloading;
    final bool offline = _offline.contains(meta.index);
    final bool playing = player != null &&
        player.isCurrent(_recitation.code, meta.index) &&
        player.playing;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (downloading)
          IconButton(
            tooltip: S.quranCancelDownload,
            onPressed: () => downloads?.cancel(_recitation.code, meta.index),
            icon: SizedBox(
              width: 20,
              height: 20,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  CircularProgressIndicator(
                    value: task?.progress,
                    strokeWidth: 2,
                  ),
                  const Icon(Icons.close_rounded, size: 11),
                ],
              ),
            ),
          )
        else if (offline)
          IconButton(
            tooltip: S.quranDeleteDownloadTitle,
            onPressed: () => _confirmDelete(meta),
            icon: Icon(
              Icons.offline_pin_rounded,
              size: 20,
              color: Theme.of(context).colorScheme.secondary,
            ),
          )
        else
          IconButton(
            tooltip: task?.state == SurahDownloadState.failed
                ? S.quranDownloadFailed
                : S.quranDownloadTitle,
            onPressed: () => _confirmDownload(meta),
            icon: Icon(
              task?.state == SurahDownloadState.failed
                  ? Icons.refresh_rounded
                  : Icons.download_rounded,
              size: 20,
              color: task?.state == SurahDownloadState.failed
                  ? Theme.of(context).colorScheme.error
                  : null,
            ),
          ),
        IconButton(
          tooltip: playing ? S.quranPause : S.quranListen,
          onPressed: player == null ? null : () => _togglePlay(meta),
          icon: Icon(
            playing
                ? Icons.pause_circle_filled_rounded
                : Icons.play_circle_fill_rounded,
            size: 26,
            color: Theme.of(context).colorScheme.secondary,
          ),
        ),
      ],
    );
  }

  Widget _playerBar() {
    final QuranPlayer? player = _player;
    if (player == null || !player.hasTrack) return const SizedBox.shrink();
    final ThemeData theme = Theme.of(context);
    final Duration? total = player.duration;
    final double max = (total?.inMilliseconds ?? 0).toDouble();
    final double value = player.position.inMilliseconds.toDouble().clamp(
          0,
          max <= 0 ? 1 : max,
        );
    return Material(
      elevation: 0,
      shape: Border(
        top: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      color: theme.colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'سورة ${player.surahName}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontFamily: AppTheme.textFont,
                        ),
                      ),
                      Text(
                        player.reciterName,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (player.error != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(
                      S.quranPlayFailed,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                IconButton(
                  onPressed: player.toggle,
                  icon: Icon(
                    player.playing
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                  ),
                ),
                IconButton(
                  tooltip: S.quranClosePlayer,
                  onPressed: player.stop,
                  icon: const Icon(Icons.close_rounded, size: 20),
                ),
              ],
            ),
            Row(
              children: <Widget>[
                Text(
                  formatAudioTime(player.position),
                  style: theme.textTheme.labelSmall,
                ),
                Expanded(
                  child: SizedBox(
                    height: 34,
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 3,
                        thumbColor: theme.colorScheme.secondary,
                        activeTrackColor: theme.colorScheme.secondary,
                        inactiveTrackColor: theme.colorScheme.outlineVariant,
                        overlayColor: Colors.transparent,
                        thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 7,
                          elevation: 0,
                          pressedElevation: 0,
                        ),
                        overlayShape: const RoundSliderOverlayShape(
                          overlayRadius: 14,
                        ),
                      ),
                      child: Slider(
                        value: value,
                        max: max <= 0 ? 1 : max,
                        onChanged: max <= 0
                            ? null
                            : (double v) =>
                                player.seek(Duration(milliseconds: v.round())),
                      ),
                    ),
                  ),
                ),
                Text(
                  formatAudioTime(total),
                  style: theme.textTheme.labelSmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final surahs = _repository.surahs;
    final List<QuranNavPoint> rubs = _nav?.rubs ?? const <QuranNavPoint>[];
    final List<QuranNavPoint> hizbs = _nav?.hizbs ?? const <QuranNavPoint>[];
    final int rows = _showHizbs
        ? hizbs.length
        : (_showRubs
            ? rubs.length
            : (_showJuz ? _juzs.length : surahs.length));
    final lastSurah = _repository.lastSurah;
    final lastAyah = _repository.lastAyah;

    return SafeArea(
      child: Column(
        children: <Widget>[
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              itemCount: rows + 3,
              itemBuilder: (context, position) {
                if (position == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Text(
                            S.quranTitle,
                            style: textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: S.drivingTitle,
                            onPressed: _player == null
                                ? null
                                : () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => DrivingModeScreen(
                                          player: _player!,
                                          repository: _repository,
                                          recitation: _recitation,
                                          surah: _repository.lastSurah,
                                        ),
                                      ),
                                    ),
                            icon: Icon(
                              Icons.directions_car_filled_rounded,
                              size: 20,
                              color: theme.colorScheme.secondary,
                            ),
                          ),
                          IconButton(
                            tooltip: S.quranDownloadsTitle,
                            onPressed: _downloads == null
                                ? null
                                : () async {
                                    await Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => QuranDownloadsScreen(
                                          recitation: _recitation,
                                          reciterName: _reciterName,
                                          downloads: _downloads!,
                                        ),
                                      ),
                                    );
                                    await _refreshOffline();
                                  },
                            icon: _downloadsIcon(theme),
                          ),
                          IconButton(
                            tooltip: S.quranSearch,
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => QuranSearchScreen(
                                  repository: _repository,
                                  search: _search,
                                ),
                              ),
                            ),
                            icon: const Icon(Icons.search_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.verified_outlined,
                            size: 13,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${S.quranSourceLine} '
                              '${_repository.textMeta['text_type'] ?? ''} · '
                              'v${_repository.textMeta['version'] ?? ''}',
                              style: textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => launchUrl(
                              Uri.parse('https://tanzil.net'),
                              mode: LaunchMode.externalApplication,
                            ),
                            style: TextButton.styleFrom(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              minimumSize: const Size(0, 32),
                            ),
                            child: const Text('tanzil.net'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          ChoiceChip(
                            label: const Text(S.surahsTab),
                            selected: !_showJuz && !_showRubs && !_showHizbs,
                            showCheckmark: false,
                            onSelected: (_) => setState(() {
                              _showJuz = false;
                              _showRubs = false;
                              _showHizbs = false;
                            }),
                          ),
                          ChoiceChip(
                            label: const Text(S.juzsTab),
                            selected: _showJuz,
                            showCheckmark: false,
                            onSelected: (_) => setState(() {
                              _showJuz = true;
                              _showRubs = false;
                              _showHizbs = false;
                            }),
                          ),
                          ChoiceChip(
                            label: const Text(S.hizbsTab),
                            selected: _showHizbs,
                            showCheckmark: false,
                            onSelected: (_) => setState(() {
                              _showHizbs = true;
                              _showJuz = false;
                              _showRubs = false;
                            }),
                          ),
                          ChoiceChip(
                            label: const Text(S.rubsTab),
                            selected: _showRubs,
                            showCheckmark: false,
                            onSelected: (_) => setState(() {
                              _showRubs = true;
                              _showJuz = false;
                              _showHizbs = false;
                            }),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: _pickRecitation,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  Icons.headphones_rounded,
                                  size: 18,
                                  color: theme.colorScheme.secondary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        '${S.quranReciterLabel}: $_reciterName',
                                        style:
                                            textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        _recitation.label,
                                        style:
                                            textTheme.labelSmall?.copyWith(
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.unfold_more_rounded,
                                  size: 18,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (!_showJuz && !_showRubs && lastSurah != null)
                        Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(22),
                            onTap: () => _open(lastSurah, ayah: lastAyah),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: <Widget>[
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: theme.colorScheme.secondary
                                          .withValues(alpha: 0.14),
                                    ),
                                    child: Icon(
                                      Icons.bookmark_added_rounded,
                                      color: theme.colorScheme.secondary,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          S.continueReading,
                                          style: textTheme.labelSmall
                                              ?.copyWith(
                                            color: theme.colorScheme
                                                .onSurfaceVariant,
                                          ),
                                        ),
                                        Text(
                                          '${_repository.surah(lastSurah)?.meta.name ?? ''}'
                                          ' · ${S.ayahWord} $lastAyah',
                                          style: textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  RowChevron(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      if (!_showJuz && !_showRubs && _recent.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 10),
                        _recentCard(theme, textTheme),
                      ],
                      const SizedBox(height: 6),
                    ],
                  );
                }
                if (position == rows + 2) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          S.quranNotice,
                          style: textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.7,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextButton.icon(
                          onPressed: _showCredits,
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(0, 32),
                          ),
                          icon: const Icon(Icons.copyright_rounded, size: 14),
                          label: Text(
                            S.quranCreditsButton,
                            style: textTheme.labelSmall,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                if (_showHizbs) {
                  final QuranNavPoint hizb = hizbs[position - 1];
                  final SurahMeta? start = _repository.surah(hizb.surah)?.meta;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => _open(hizb.surah, ayah: hizb.ayah),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: <Widget>[
                              Container(
                                width: 34,
                                height: 34,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.secondary
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${hizb.index}',
                                  style: textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: theme.colorScheme.secondary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  '${S.hizbWord} ${hizb.index} · '
                                  '${start?.name ?? ''} ${hizb.ayah}',
                                  style: textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              RowChevron(
                                size: 18,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }
                if (_showRubs) {
                  final QuranNavPoint rub = rubs[position - 1];
                  final SurahMeta? start = _repository.surah(rub.surah)?.meta;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => _open(rub.surah, ayah: rub.ayah),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: <Widget>[
                              Container(
                                width: 34,
                                height: 34,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.secondary
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${rub.index}',
                                  style: textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: theme.colorScheme.secondary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  '${S.rubWord} ${rub.index} · '
                                  '${start?.name ?? ''} ${rub.ayah}',
                                  style: textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              RowChevron(
                                size: 18,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }
                if (_showJuz) {
                  final juz = _juzs[position - 1];
                  final start = _repository.surah(juz.surah)?.meta;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => _open(juz.surah, ayah: juz.ayah),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: <Widget>[
                              Container(
                                width: 34,
                                height: 34,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.secondary
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${juz.index}',
                                  style: textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: theme.colorScheme.secondary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  '${S.juzWord} ${juz.index} · '
                                  '${start?.name ?? ''} ${juz.ayah}',
                                  style: textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              RowChevron(
                                size: 18,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }
                final meta = surahs[position - 1];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => _open(meta.index),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          children: <Widget>[
                            Container(
                              width: 34,
                              height: 34,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.secondary
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                arabicNumber(meta.index),
                                style: textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: theme.colorScheme.secondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    meta.name,
                                    style: textTheme.titleMedium?.copyWith(
                                      fontFamily: AppTheme.textFont,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Row(
                                    children: <Widget>[
                                      _RevelationMark(isMeccan: meta.isMeccan),
                                      const SizedBox(width: 5),
                                      Text(
                                        '${meta.isMeccan ? S.meccan : S.medinan}'
                                        ' · ${arabicNumber(meta.ayas)} '
                                        '${S.ayahWord}',
                                        style: textTheme.labelSmall?.copyWith(
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            _surahActions(meta),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          _playerBar(),
        ],
      ),
    );
  }
}

/// علامة مكان النزول: الكعبة للسور المكية، والقبة الخضراء للمدنية.
class _RevelationMark extends StatelessWidget {
  const _RevelationMark({required this.isMeccan});

  final bool isMeccan;

  @override
  Widget build(BuildContext context) {
    if (isMeccan) {
      return Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: const Color(0xFF141414),
          borderRadius: BorderRadius.circular(2.5),
          border: Border.all(
            color: const Color(0xFFC9A227).withValues(alpha: 0.9),
            width: 0.8,
          ),
        ),
        child: Align(
          alignment: const Alignment(0, -0.3),
          child: Container(
            height: 1.6,
            color: const Color(0xFFC9A227).withValues(alpha: 0.95),
          ),
        ),
      );
    }
    return Container(
      width: 12,
      height: 12,
      decoration: const BoxDecoration(
        color: Color(0xFF1E6B3A),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(6),
          bottom: Radius.circular(1),
        ),
      ),
    );
  }
}
