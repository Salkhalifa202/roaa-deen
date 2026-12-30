import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import 'mushaf_style.dart';

/// الشريط السفلي الأخضر زي مرجع المستخدم: شريط تقدّم رفيع فوقه، وتحته خمسة
/// أزرار — تشغيل، علامة، المصحف، أسهم تنقّل بين الصفحات، بحث. مفيش مفتاح
/// تجويد هنا: المفتاح بقى شاشة مستقلة.
class MushafGreenNav extends StatelessWidget {
  const MushafGreenNav({
    super.key,
    required this.pageNumber,
    required this.progress,
    required this.onPrevious,
    required this.onNext,
    required this.onPlay,
    required this.onBookmark,
    required this.onSearch,
    this.style = MushafStyle.emerald,
  });

  final int pageNumber;
  final double progress;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onPlay;
  final VoidCallback onBookmark;
  final VoidCallback onSearch;
  final MushafStyle style;

  @override
  Widget build(BuildContext context) {
    final Color ink = style.barText;
    // البار شبه شفاف وبيمشي فوق الصفحة (extendBody) — الضباب بيخلّي الحبر
    // اللي تحته يبان كظلّ، مش كشريط مصمت زي الأول.
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          color: style.barColor.withValues(alpha: 0.84),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // شريط التقدّم جوه البار نفسه، مش فوقه: كريمي على أخضر باين
              // ومقروء، ومقبضه ٨ نقط يتلقط بالإصبع.
              SizedBox(
                height: 26,
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 4,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
                    activeTrackColor: ink,
                    inactiveTrackColor: ink.withValues(alpha: 0.30),
                    thumbColor: ink,
                    overlayColor: ink.withValues(alpha: 0.16),
                  ),
                  child: Slider(
                    value: progress.clamp(0.0, 1.0),
                    onChanged: (_) {},
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 0, 6, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    _IconButton(
                        icon: Icons.play_arrow_rounded, onTap: onPlay, ink: ink),
                    _IconButton(
                        icon: Icons.bookmark_border_rounded,
                        onTap: onBookmark,
                        ink: ink),
                    _IconButton(
                      icon: Icons.auto_stories_rounded,
                      onTap: onBookmark,
                      ink: ink,
                      badge: arabicNumber(pageNumber),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        _IconButton(
                            icon: Icons.keyboard_arrow_down_rounded,
                            onTap: onNext,
                            ink: ink),
                        _IconButton(
                            icon: Icons.keyboard_arrow_up_rounded,
                            onTap: onPrevious,
                            ink: ink),
                      ],
                    ),
                    _IconButton(
                        icon: Icons.search_rounded, onTap: onSearch, ink: ink),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton({
    required this.icon,
    required this.onTap,
    required this.ink,
    this.badge,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color ink;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, color: ink, size: 24),
            if (badge != null)
              Text(
                badge!,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 9,
                  color: ink,
                  height: 1,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
