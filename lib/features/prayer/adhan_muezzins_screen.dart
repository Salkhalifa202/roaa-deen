import 'package:material_ui/material_ui.dart';

import '../../core/notifications.dart';
import '../../core/settings_controller.dart';
import '../../core/strings.dart';
import '../../theme/royal_ornament.dart';
import 'adhan_library.dart';
import 'adhan_muezzins.dart';
import 'adhan_sounds.dart';

/// «أصوات الأذان»: قايمة المؤذنين اللي طلبها صاحب التطبيق — كل واحد بعلم
/// بلده، وزرار تشغيل للاستماع، وعلامة ✓ على المختار.
///
/// اللي مفيش تسجيله عندنا بيبان بحالته الحقيقية («التسجيل مش متاح») ومش
/// بيقبل الاختيار، بدل ما نحط صوت مؤذن تاني مكانه.
class AdhanMuezzinsScreen extends StatefulWidget {
  const AdhanMuezzinsScreen({super.key});

  @override
  State<AdhanMuezzinsScreen> createState() => _AdhanMuezzinsScreenState();
}

class _AdhanMuezzinsScreenState extends State<AdhanMuezzinsScreen> {
  /// معرّف التسجيل اللي بيتشغّل دلوقتي (مش معرّف المؤذن).
  String? _playing;

  /// تسجيل بيتنزّل دلوقتي.
  String? _downloading;

  @override
  void dispose() {
    NotificationBridge.stopSound();
    super.dispose();
  }

  Future<void> _preview(AdhanSound sound) async {
    if (_playing == sound.id) {
      await NotificationBridge.stopSound();
      if (mounted) setState(() => _playing = null);
      return;
    }
    String asset = sound.asset;
    if (sound.remote) {
      asset = await AdhanLibrary.instance.localPath(sound) ?? '';
      if (asset.isEmpty) {
        // مش متنزّل: ننزّله مرة واحدة وبعدها نسمّعه.
        setState(() => _downloading = sound.id);
        await AdhanLibrary.instance.download(sound);
        asset = await AdhanLibrary.instance.localPath(sound) ?? '';
        if (mounted) setState(() => _downloading = null);
      }
    }
    if (asset.isEmpty) return;
    await NotificationBridge.previewSound(asset);
    if (mounted) setState(() => _playing = sound.id);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color gold = RoyalPalette.goldFor(context);
    final SettingsController settings = SettingsController.instance;
    final int available =
        adhanMuezzins.where((AdhanMuezzin m) => m.hasRecording).length;

    return RoyalSectionScaffold(
      title: S.adhanMuezzinsTitle,
      child: AnimatedBuilder(
        animation: settings,
        builder: (BuildContext context, Widget? _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
            children: <Widget>[
              Text(
                '${S.adhanMuezzinsNote} '
                '${arabicCountLocal(available)}/${arabicCountLocal(adhanMuezzins.length)}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 12),
              for (final AdhanMuezzin muezzin in adhanMuezzins)
                _MuezzinRow(
                  muezzin: muezzin,
                  selected: muezzin.soundId != null &&
                      settings.adhanSoundId == muezzin.soundId,
                  playing: muezzin.soundId != null &&
                      _playing == muezzin.soundId,
                  downloading: muezzin.soundId != null &&
                      _downloading == muezzin.soundId,
                  onPlay: muezzin.soundId == null
                      ? null
                      : () => _preview(adhanSoundById(muezzin.soundId!)),
                  onSelect: muezzin.soundId == null
                      ? null
                      : () async {
                          final ScaffoldMessengerState messenger =
                              ScaffoldMessenger.of(context);
                          await settings.setAdhanSoundId(muezzin.soundId!);
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                '${S.adhanMuezzinSelected} ${muezzin.label}',
                              ),
                            ),
                          );
                        },
                  gold: gold,
                ),
              const SizedBox(height: 10),
              Text(
                S.adhanMuezzinsLicence,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.7,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// رقم عربي لعدد صغير. مستقل هنا عشان الشاشة متعتمدش على شاشة تانية.
String arabicCountLocal(int value) {
  const List<String> digits = <String>[
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];
  final StringBuffer out = StringBuffer();
  for (final String ch in '$value'.split('')) {
    final int at = '0123456789'.indexOf(ch);
    out.write(at >= 0 ? digits[at] : ch);
  }
  return out.toString();
}

class _CountryBadge extends StatelessWidget {
  const _CountryBadge({required this.country, this.code});

  final String? country;
  final String? code;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    if (country == null) {
      return Icon(
        Icons.public_rounded,
        size: 18,
        color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // علم صورة مش إيموجي: الإيموجي بيطلع مربع فاضي على أجهزة كتير.
          if (code != null) ...<Widget>[
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2.5),
                border: Border.all(
                  color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.35),
                  width: 0.7,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: Image.asset(
                'assets/flags/$code.png',
                width: 22,
                height: 15,
                fit: BoxFit.cover,
                errorBuilder: (BuildContext context, Object _, StackTrace? _) =>
                    const SizedBox.shrink(),
                ),
              ),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            country!,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _MuezzinRow extends StatelessWidget {
  const _MuezzinRow({
    required this.muezzin,
    required this.selected,
    required this.playing,
    required this.downloading,
    required this.onPlay,
    required this.onSelect,
    required this.gold,
  });

  final AdhanMuezzin muezzin;
  final bool selected;
  final bool playing;
  final bool downloading;
  final Future<void> Function()? onPlay;
  final Future<void> Function()? onSelect;
  final Color gold;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool hasRecording = muezzin.hasRecording;
    // البلد ظاهر في الشارة، فالسطر التاني بيقول حالة التسجيل بس.
    final String subtitle =
        hasRecording ? S.adhanMuezzinReady : S.adhanMuezzinNoRecording;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RoyalCard(
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onSelect == null ? null : () => onSelect!(),
          child: Row(
            children: <Widget>[
              // علم البلد كشارة نصية مش إيموجي: الإيموجي بيعتمد على خط النظام
              // وبيطلع مربع فاضي على أجهزة كتير (وبان مربع في اللقطة).
              _CountryBadge(country: muezzin.country, code: muezzin.flagCode),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      muezzin.label,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (hasRecording)
                downloading
                    ? const SizedBox(
                        width: 40,
                        height: 20,
                        child: Center(
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      )
                    : IconButton(
                        tooltip:
                            playing ? S.adhanMuezzinStop : S.adhanMuezzinPlay,
                        onPressed: () => onPlay!(),
                        icon: Icon(
                          playing
                              ? Icons.stop_circle_outlined
                              : Icons.play_circle_outline_rounded,
                          color: theme.colorScheme.secondary,
                        ),
                      ),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : hasRecording
                        ? Icons.radio_button_unchecked
                        : Icons.lock_outline_rounded,
                size: 20,
                color: selected
                    ? gold
                    : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
              ),
              const SizedBox(width: 6),
            ],
          ),
        ),
      ),
    );
  }
}
