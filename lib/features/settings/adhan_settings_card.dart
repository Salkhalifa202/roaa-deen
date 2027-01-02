import 'package:material_ui/material_ui.dart';

import '../../core/notifications.dart';
import '../../core/settings_controller.dart';
import '../../core/strings.dart';
import '../prayer/adhan_background.dart';
import '../quran/quran_audio_player.dart' show formatAudioTime;
import '../prayer/adhan_controller.dart';
import '../prayer/adhan_library.dart';
import '../prayer/adhan_screen.dart';
import '../prayer/adhan_sounds.dart';
import '../prayer/adhan_muezzins.dart';
import '../prayer/adhan_muezzins_screen.dart';
import '../prayer/prayer_service.dart';
import '../../widgets/row_chevron.dart';

/// قسم «الأذان والتنبيهات» في الإعدادات.
///
/// بيعرض حالة الإذونات الحقيقية على الجهاز (إشعارات، منبهات دقيقة،
/// استثناء البطارية) وبيقول للمستخدم يعمل إيه بالظبط لو حاجة ناقصة،
/// بدل ما يطلب الإذن من غير تفسير.
class AdhanSettingsCard extends StatefulWidget {
  const AdhanSettingsCard({super.key});

  @override
  State<AdhanSettingsCard> createState() => _AdhanSettingsCardState();
}

class _AdhanSettingsCardState extends State<AdhanSettingsCard>
    with WidgetsBindingObserver {
  NotificationStatus _status = const NotificationStatus();
  bool _loading = true;

  /// التسجيل اللي بيتعاين دلوقتي — عشان نفس الزرار يوقف اللي بدأه.
  String? _previewing;

  /// الملف المختار من الجهاز بقى مش مقروء — بنقوله هنا قبل وقت الأذان.
  bool _localMissing = false;

  /// آخر تسجيل اتمسح وكانت صلوات بتستخدمه: بنقول أنها رجعت لنغمة الجهاز.
  String? _deletedNote;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadStatus();
    _checkLocal();
    // الفهرس بيتقرا كل مرة الشاشة تفتح، مش من كاش.
    AdhanLibrary.instance.addListener(_onLibrary);
    AdhanLibrary.instance.refresh();
  }

  @override
  void dispose() {
    AdhanLibrary.instance.removeListener(_onLibrary);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _onLibrary() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _loadStatus();
  }

  Future<void> _loadStatus() async {
    final NotificationStatus status = await NotificationBridge.status();
    if (!mounted) return;
    setState(() {
      _status = status;
      _loading = false;
    });
  }

  Future<void> _afterChange() async {
    await AdhanController.sync();
    await _loadStatus();
  }

  Future<void> _explain(String reason, Future<void> Function() action) async {
    final bool? go = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(S.adhanStatusTitle),
        content: Text(reason, style: const TextStyle(height: 1.7)),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(S.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(S.adhanAllow),
          ),
        ],
      ),
    );
    if (go != true) return;
    await action();
    await _loadStatus();
  }

  static const List<String> _prayerOrder = <String>[
    'fajr',
    'dhuhr',
    'asr',
    'maghrib',
    'isha',
  ];

  String _prayerName(String key) {
    switch (key) {
      case 'fajr':
        return S.fajr;
      case 'dhuhr':
        return S.dhuhr;
      case 'asr':
        return S.asr;
      case 'maghrib':
        return S.maghrib;
      default:
        return S.isha;
    }
  }

  /// زرار واحد بيبدأ المعاينة وبيوقفها: نفس اللي بيحصل من إشعار الأذان.
  Future<void> _togglePreview(String asset) async {
    if (_previewing == asset) {
      await NotificationBridge.stopSound();
      if (mounted) setState(() => _previewing = null);
      return;
    }
    await NotificationBridge.previewSound(asset);
    if (mounted) setState(() => _previewing = asset);
  }

  Future<void> _pickPrayerSound(String prayer) async {
    final SettingsController settings = SettingsController.instance;
    final String? picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) {
        final ThemeData theme = Theme.of(context);
        final String current = settings.adhanSoundIdFor(prayer);
        return ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: <Widget>[
            Text(
              '${S.adhanPrayerSoundPick} — ${_prayerName(prayer)}',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            for (final AdhanSound sound in adhanSounds)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  current == sound.id
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: current == sound.id
                      ? theme.colorScheme.secondary
                      : theme.colorScheme.onSurfaceVariant,
                ),
                title: Text(sound.name),
                subtitle: sound.isDeviceTone
                    ? const Text(S.adhanSoundDeviceNote)
                    : Text(
                        sound.shortLine ?? '',
                        style: theme.textTheme.labelSmall,
                      ),
                trailing: sound.isDeviceTone
                    ? null
                    : IconButton(
                        tooltip: _previewing == sound.asset
                            ? S.adhanPreviewStop
                            : S.adhanSoundPreview,
                        onPressed: () => _togglePreview(sound.asset),
                        icon: Icon(
                          _previewing == sound.asset
                              ? Icons.stop_circle_outlined
                              : Icons.play_circle_outline_rounded,
                        ),
                      ),
                onTap: () => Navigator.of(context).pop(sound.id),
              ),
          ],
        );
      },
    );
    if (picked == null) return;
    await settings.setAdhanSoundFor(prayer, picked);
    await _afterChange();
  }

  /// بنختبر الملف المختار أول ما الشاشة تفتح، مش وقت الأذان.
  Future<void> _checkLocal() async {
    final String? uri = SettingsController.instance.adhanLocalUri;
    if (uri == null || uri.isEmpty) {
      if (mounted) setState(() => _localMissing = false);
      return;
    }
    final bool ok = await NotificationBridge.checkLocalSound(uri);
    if (mounted) setState(() => _localMissing = !ok);
  }

  Future<void> _pickLocal() async {
    final Map<String, String>? picked = await NotificationBridge.pickLocalSound();
    if (picked == null) return;
    await SettingsController.instance
        .setAdhanLocal(picked['uri'] ?? '', picked['label'] ?? '');
    await _checkLocal();
    await _afterChange();
  }

  String _localSubtitle(SettingsController settings) {
    if (_localMissing) return S.adhanLocalMissing;
    final String? label = settings.adhanLocalLabel;
    if (label == null || label.isEmpty) return S.adhanLocalNone;
    return label;
  }

  /// معاينة الشاشة: نفس شاشة الأذان اللي الإشعار بيفتحها، بالصوت والخلفية
  /// المختارين، عشان يحكم على الشكل والصوت مع بعض قبل وقت الصلاة.
  Future<void> _previewScreen() async {
    final SettingsController settings = SettingsController.instance;
    final NextPrayer next = PrayerService.next(
      location: PrayerService.savedOrDefault(),
      methodKey: settings.methodKey,
      hanafi: settings.hanafi,
    );
    await AdhanScreen.open(
      context,
      prayerKey: next.slot.key,
      prayerLabel: next.slot.name,
      timeLabel: formatClock(next.slot.time),
    );
  }

  /// صف صوت واحد: اختيار، معاينة، وتنزيل/مسح لتسجيلات المكتبة.
  Widget _soundRow(
    BuildContext context,
    SettingsController settings,
    AdhanSound sound,
  ) {
    final ThemeData theme = Theme.of(context);
    final AdhanLibrary library = AdhanLibrary.instance;
    final bool selected = settings.adhanSoundId == sound.id;
    final bool downloaded = library.isDownloaded(sound);
    final double? progress = library.progressOf(sound);
    final String? rowError = library.errorOf(sound);

    final String subtitle;
    if (sound.isDeviceTone) {
      subtitle = S.adhanSoundDeviceNote;
    } else if (sound.isLocal) {
      subtitle = settings.adhanLocalLabel ?? S.adhanLocalNone;
    } else {
      // الاسم فوق فيه اسم الشيخ خلاص، فالسطر تحته بيقول البلد والمدة بس.
      final String country = sound.country ?? '';
      final String duration = sound.durationSeconds > 0
          ? formatAudioTime(Duration(seconds: sound.durationSeconds))
          : '';
      final String line = <String>[country, duration]
          .where((String part) => part.isNotEmpty)
          .join(' · ');
      // اللي اختفى من الفهرس بيفضل معروض، بس بيتقال إنه مش في المكتبة.
      subtitle = library.isOrphan(sound) ? '$line · $libraryOrphan' : line;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ListTile(
          dense: true,
          selected: selected,
          leading: Icon(
            selected
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_unchecked_rounded,
            color: selected
                ? theme.colorScheme.secondary
                : theme.colorScheme.onSurfaceVariant,
          ),
          title: Text(
            sound.name,
            style: theme.textTheme.titleSmall?.copyWith(fontSize: 13.5),
          ),
          subtitle: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (downloaded) ...<Widget>[
                Icon(
                  Icons.offline_pin_rounded,
                  size: 13,
                  color: theme.colorScheme.secondary,
                ),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(subtitle, style: theme.textTheme.labelSmall),
              ),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (progress != null)
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 2,
                  ),
                )
              else if (sound.remote)
                // التنزيل والمسح زرارين منفصلين: أيقونة واحدة بتتقلب معناها
                // مش ظاهر للمستخدم إن التنزيل بيتشال.
                IconButton(
                  tooltip: downloaded ? libraryDelete : libraryDownload,
                  visualDensity: VisualDensity.compact,
                  onPressed: () async {
                    if (downloaded) {
                      final List<String> moved = <String>[];
                      if (settings.adhanSoundId == sound.id) {
                        await settings.setAdhanSoundId(deviceTone.id);
                      }
                      for (final String prayer in _prayerOrder) {
                        if (settings.adhanSoundIdFor(prayer) == sound.id) {
                          await settings.setAdhanSoundFor(prayer, deviceTone.id);
                          moved.add(_prayerName(prayer));
                        }
                      }
                      await library.delete(sound);
                      if (mounted) {
                        setState(() {
                          _deletedNote = moved.isEmpty
                              ? null
                              : '${S.adhanSoundDeletedMoved} ${moved.join('، ')}';
                        });
                      }
                      return;
                    }
                    await library.download(sound);
                    if (mounted) setState(() {});
                  },
                  icon: Icon(
                    downloaded
                        ? Icons.delete_outline_rounded
                        : Icons.download_rounded,
                    size: 20,
                    color: downloaded ? theme.colorScheme.error : null,
                  ),
                ),
              if (!sound.isDeviceTone &&
                  !(sound.isLocal && (settings.adhanLocalUri ?? '').isEmpty))
                IconButton(
                  tooltip: S.adhanSoundPreview,
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _previewSound(sound, settings),
                  icon: const Icon(
                    Icons.play_circle_outline_rounded,
                    size: 20,
                  ),
                ),
            ],
          ),
          onTap: () async {
            await settings.setAdhanSoundId(sound.id);
            await _afterChange();
          },
        ),
        if (rowError != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 56, bottom: 6),
            child: Text(
              rowError,
              style: theme.textTheme.labelSmall
                  ?.copyWith(color: theme.colorScheme.error),
            ),
          ),
      ],
    );
  }

  /// بيقسّم عناصر القسم الواحد على كروت مستقلة عند كل Divider.
  List<Widget> _cards(List<Widget> items) {
    final List<Widget> cards = <Widget>[];
    List<Widget> current = <Widget>[];
    void flush() {
      if (current.isEmpty) return;
      if (cards.isNotEmpty) cards.add(const SizedBox(height: 14));
      cards.add(Card(child: Column(children: current)));
      current = <Widget>[];
    }

    for (final Widget item in items) {
      if (item is Divider) {
        flush();
        continue;
      }
      current.add(item);
    }
    flush();
    return cards;
  }

  /// معاينة صوت واحد: الملف المتنزّل أو المحلي أو الأصلي.
  Future<void> _previewSound(
    AdhanSound sound,
    SettingsController settings,
  ) async {
    String asset;
    if (sound.isLocal) {
      asset = settings.adhanLocalUri ?? '';
    } else if (sound.remote) {
      asset = await AdhanLibrary.instance.localPath(sound) ?? '';
    } else {
      asset = sound.asset;
    }
    if (asset.isEmpty) return;
    await _togglePreview(asset);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final SettingsController settings = SettingsController.instance;

    return AnimatedBuilder(
      animation: settings,
      builder: (BuildContext context, Widget? _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // كل قسم في كارت لوحده: الفاصل بين الأقسام هو Divider، وبنقسّم
            // عليه بدل ما الشاشة كلها تبقى كارت واحد طويل.
            ..._cards(<Widget>[
                  SwitchListTile(
                    title: Text(
                      S.adhanTitle,
                      style: textTheme.bodyLarge
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(S.adhanSubtitle),
                    value: settings.adhanEnabled,
                    onChanged: (bool value) async {
                      await settings.setAdhanEnabled(value);
                      await _afterChange();
                    },
                  ),
                  if (settings.adhanEnabled) ...<Widget>[
                    Divider(height: 1, color: theme.dividerColor),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          S.adhanPerPrayer,
                          style: textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 6, 10, 12),
                      child: Row(
                        children: <Widget>[
                          for (final String key in SettingsController.prayerKeys)
                            Expanded(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 2),
                                child: FilterChip(
                                  label: Text(
                                    PrayerService.nameOf(key),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: textTheme.labelMedium,
                                  ),
                                  labelPadding: EdgeInsets.zero,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 8,
                                  ),
                                  visualDensity: VisualDensity.compact,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  selected: settings.adhanPrayers.contains(key),
                                  showCheckmark: false,
                                  onSelected: (bool selected) async {
                                    await settings.setAdhanPrayer(key, selected);
                                    await _afterChange();
                                  },
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (settings.adhanPrayers.isEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: Text(
                          S.adhanNoneSelected,
                          style: textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ),
                    Divider(height: 1, color: theme.dividerColor),
                    SwitchListTile(
                      title: Text(S.adhanSoundTitle),
                      subtitle: const Text(S.adhanSoundSubtitle),
                      value: settings.adhanSound,
                      onChanged: (bool value) async {
                        await settings.setAdhanSound(value);
                        await _afterChange();
                      },
                    ),
                    Divider(height: 1, color: theme.dividerColor),
                    ListTile(
                      leading: Icon(
                        Icons.record_voice_over_outlined,
                        color: theme.colorScheme.secondary,
                      ),
                      title: const Text(S.adhanMuezzinsTitle),
                      subtitle: Text(
                        '${arabicCountLocal(adhanMuezzinsWithRecording.length)}'
                        ' من ${arabicCountLocal(adhanMuezzins.length)} بمؤذنهم',
                        style: textTheme.labelSmall,
                      ),
                      trailing: const RowChevron(),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (BuildContext context) =>
                              const AdhanMuezzinsScreen(),
                        ),
                      ),
                    ),
                    if (settings.adhanSound && adhanSounds.length > 1) ...<Widget>[
                      Divider(height: 1, color: theme.dividerColor),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            S.adhanSoundPick,
                            style: textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                      if (AdhanLibrary.instance.state ==
                          AdhanLibraryState.failed)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                          child: Text(
                            AdhanLibrary.instance.error ?? libraryFailed,
                            style: textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.error,
                              height: 1.6,
                            ),
                          ),
                        ),
                      if (AdhanLibrary.instance.state ==
                          AdhanLibraryState.loading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        ),
                      for (final AdhanSound sound in adhanSounds)
                        _soundRow(context, settings, sound),
                      if (_deletedNote != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                          child: Text(
                            _deletedNote!,
                            style: textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              height: 1.6,
                            ),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: Text(
                          S.adhanSoundFullNote,
                          style: textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.7,
                          ),
                        ),
                      ),
                      Divider(height: 1, color: theme.dividerColor),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              S.adhanPerPrayerTitle,
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              S.adhanPerPrayerSubtitle,
                              style: textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                height: 1.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                      for (final String prayer in _prayerOrder)
                        ListTile(
                          dense: true,
                          title: Text(_prayerName(prayer)),
                          subtitle: Text(
                            adhanSoundById(
                              settings.adhanSoundIdFor(prayer),
                            ).name,
                            style: textTheme.labelSmall,
                          ),
                          trailing: const RowChevron(size: 18),
                          onTap: () => _pickPrayerSound(prayer),
                        ),
                      Divider(height: 1, color: theme.dividerColor),
                      SwitchListTile(
                        title: const Text(S.adhanEarlyTitle),
                        subtitle: const Text(S.adhanEarlySubtitle),
                        value: settings.adhanEarlyEnabled,
                        onChanged: (bool value) async {
                          await settings.setAdhanEarlyEnabled(value);
                          await _afterChange();
                        },
                      ),
                      if (settings.adhanEarlyEnabled)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                          child: Row(
                            children: <Widget>[
                              for (final int minutes in <int>[5, 10, 15])
                                Padding(
                                  padding:
                                      const EdgeInsetsDirectional.only(end: 8),
                                  child: ChoiceChip(
                                    label: Text(
                                      minutes == 15
                                          ? 'ربع ساعة'
                                          : minutes == 10
                                              ? 'عشر دقائق'
                                              : 'خمس دقائق',
                                    ),
                                    selected:
                                        settings.adhanEarlyMinutes == minutes,
                                    showCheckmark: false,
                                    onSelected: (_) async {
                                      await settings
                                          .setAdhanEarlyMinutes(minutes);
                                      await _afterChange();
                                    },
                                  ),
                                ),
                            ],
                          ),
                        ),
                      Divider(height: 1, color: theme.dividerColor),
                      ListTile(
                        title: const Text(S.adhanLocalTitle),
                        subtitle: Text(
                          _localSubtitle(settings),
                          style: _localMissing
                              ? textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.error,
                                )
                              : textTheme.labelSmall,
                        ),
                        trailing: TextButton(
                          onPressed: _pickLocal,
                          child: const Text(S.adhanLocalPick),
                        ),
                      ),
                      Divider(height: 1, color: theme.dividerColor),
                      SwitchListTile(
                        title: const Text(S.adhanVibrateTitle),
                        subtitle: const Text(S.adhanVibrateSubtitle),
                        value: settings.adhanVibrate,
                        onChanged: (bool value) async {
                          await settings.setAdhanVibrate(value);
                          await _afterChange();
                        },
                      ),
                      Divider(height: 1, color: theme.dividerColor),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            S.adhanBackgroundTitle,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            for (final AdhanBackground background
                                in adhanBackgrounds)
                              ChoiceChip(
                                label: Text(background.name),
                                selected:
                                    settings.adhanBackgroundId == background.id,
                                showCheckmark: false,
                                onSelected: (_) async {
                                  await settings
                                      .setAdhanBackground(background.id);
                                  await _afterChange();
                                },
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
            ]),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _previewScreen,
                icon: const Icon(Icons.play_circle_fill_rounded),
                label: const Text(S.adhanPreviewScreen),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        S.adhanStatusTitle,
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    )
                  else if (!_status.supported)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      child: Text(
                        S.adhanUnsupported,
                        style: textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  else ...<Widget>[
                    _StatusRow(
                      ok: _status.notifications,
                      label: S.adhanPermNotifications,
                      why: S.adhanWhyNotifications,
                      actionLabel: S.adhanAllow,
                      onAction: () => _explain(
                        S.adhanWhyNotifications,
                        NotificationBridge.requestNotifications,
                      ),
                    ),
                    _StatusRow(
                      ok: _status.exactAlarms,
                      label: S.adhanPermExact,
                      why: S.adhanWhyExact,
                      actionLabel: S.adhanAllow,
                      onAction: () => _explain(
                        S.adhanWhyExact,
                        NotificationBridge.openExactAlarmSettings,
                      ),
                    ),
                    _StatusRow(
                      ok: _status.batteryUnrestricted,
                      label: S.adhanPermBattery,
                      why: S.adhanWhyBattery,
                      actionLabel: S.adhanAllow,
                      onAction: () => _explain(
                        S.adhanWhyBattery,
                        NotificationBridge.requestBatteryExemption,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                      child: Text(
                        '${S.adhanDeviceNote}\n\n${S.adhanScheduleNote}',
                        style: textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.7,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: SwitchListTile(
                title: Text(S.adhanCountdownTitle),
                subtitle: const Text(S.adhanCountdownSubtitle),
                value: settings.countdownEnabled,
                onChanged: (bool value) async {
                  await settings.setCountdownEnabled(value);
                  await _afterChange();
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.ok,
    required this.label,
    required this.why,
    required this.actionLabel,
    required this.onAction,
  });

  final bool ok;
  final String label;
  final String why;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    return ListTile(
      dense: true,
      leading: Icon(
        ok ? Icons.check_circle_rounded : Icons.error_outline_rounded,
        color: ok ? theme.colorScheme.secondary : theme.colorScheme.error,
        size: 20,
      ),
      title: Text(label, style: textTheme.bodyMedium),
      subtitle: ok ? null : Text(why, style: textTheme.labelSmall),
      trailing: ok
          ? Text(
              S.adhanGranted,
              style: textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.secondary,
              ),
            )
          : TextButton(onPressed: onAction, child: Text(actionLabel)),
    );
  }
}
