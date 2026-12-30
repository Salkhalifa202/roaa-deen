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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        // شريط التقدّم: رفيع، فوق البار مباشرة.
        SizedBox(
          height: 14,
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
              overlayShape: SliderComponentShape.noOverlay,
              activeTrackColor: ink,
              inactiveTrackColor: ink.withValues(alpha: 0.35),
              thumbColor: ink,
            ),
            child: Slider(value: progress.clamp(0.0, 1.0), onChanged: (_) {}),
          ),
        ),
        Container(
          color: style.barColor,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              _IconButton(icon: Icons.play_arrow_rounded, onTap: onPlay, ink: ink),
              _IconButton(
                  icon: Icons.bookmark_border_rounded, onTap: onBookmark, ink: ink),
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
              _IconButton(icon: Icons.search_rounded, onTap: onSearch, ink: ink),
            ],
          ),
        ),
      ],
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
