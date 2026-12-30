import 'package:material_ui/material_ui.dart';

import '../../core/strings.dart';
import 'quran_audio_player.dart';
import 'quran_repository.dart';
import 'reciters.dart';

/// وضع القيادة: شاشة بأزرار كبيرة عالية التباين — تشغيل/إيقاف، والسورة
/// اللي بعدها واللي قبلها — عشان السواق يتحكم من غير ما يبص للشاشة كتير.
class DrivingModeScreen extends StatefulWidget {
  const DrivingModeScreen({
    super.key,
    required this.player,
    required this.repository,
    this.recitation,
    this.surah,
  });

  final QuranPlayer player;
  final QuranRepository repository;
  final QuranRecitation? recitation;
  final int? surah;

  @override
  State<DrivingModeScreen> createState() => _DrivingModeScreenState();
}

class _DrivingModeScreenState extends State<DrivingModeScreen> {
  late int _surah;

  @override
  void initState() {
    super.initState();
    _surah = (widget.surah ?? widget.repository.lastSurah ?? 1).clamp(
      1,
      114,
    );
  }

  Future<void> _play(int surah) async {
    final QuranRecitation? recitation = widget.recitation;
    if (recitation == null) return;
    final SurahMeta? meta = widget.repository.surah(surah)?.meta;
    if (meta == null) return;
    await widget.player.play(
      recitation.code,
      surah,
      surahName: meta.name,
      reciterName: recitation.label,
    );
    if (mounted) setState(() => _surah = surah);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final SurahMeta? meta = widget.repository.surah(_surah)?.meta;
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0C),
      appBar: AppBar(
        title: const Text(S.drivingTitle),
        backgroundColor: const Color(0xFF0B0B0C),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              Text(
                meta?.name ?? '',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 44,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.4,
                ),
              ),
              AnimatedBuilder(
                animation: widget.player,
                builder: (BuildContext context, Widget? _) {
                  final bool playing = widget.player.playing;
                  return SizedBox(
                    width: 200,
                    height: 200,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        shape: const CircleBorder(),
                        backgroundColor: const Color(0xFFC9A227),
                        foregroundColor: const Color(0xFF0B0B0C),
                      ),
                      onPressed: () async {
                        if (widget.player.hasTrack) {
                          await widget.player.toggle();
                        } else {
                          await _play(_surah);
                        }
                      },
                      child: Icon(
                        playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        size: 110,
                      ),
                    ),
                  );
                },
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: <Widget>[
                  _bigButton(
                    icon: Icons.skip_previous_rounded,
                    label: S.drivingPrevious,
                    onTap: () {
                      final int target = (_surah - 1).clamp(1, 114);
                      _play(target);
                    },
                  ),
                  _bigButton(
                    icon: Icons.skip_next_rounded,
                    label: S.drivingNext,
                    onTap: () {
                      final int target = (_surah + 1).clamp(1, 114);
                      _play(target);
                    },
                  ),
                ],
              ),
              Text(
                widget.player.error ?? '',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: theme.colorScheme.error,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bigButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          width: 130,
          height: 130,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              side: const BorderSide(color: Color(0xFFC9A227), width: 2),
              foregroundColor: Colors.white,
            ),
            onPressed: onTap,
            child: Icon(icon, size: 72),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 18,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }
}
