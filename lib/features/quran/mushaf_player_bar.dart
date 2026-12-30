// شريط المشغّل أسفل صفحة المصحف: التشغيل، القارئ، الآية الجارية، التكرار،
// والتنقّل — ورقم الصفحة والجزء والحزب مكانهم هنا بدل تذييل منفصل.
import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import '../../theme/app_theme.dart';
import '../../theme/royal_ornament.dart';
import 'mushaf_page_frame.dart';

class MushafPlayerBar extends StatelessWidget {
  const MushafPlayerBar({
    super.key,
    required this.pageNumber,
    required this.surahName,
    required this.ayah,
    required this.juzName,
    required this.hizb,
    required this.reciter,
    this.tone = MushafTone.cream,
    this.playing = true,
    this.height = 82,
    this.onPlay,
    this.onPrev,
    this.onNext,
    this.onRepeat,
  });

  final int pageNumber;
  final String surahName;
  final int ayah;
  final String juzName;
  final int hizb;
  final String reciter;
  final MushafTone tone;
  final bool playing;
  final double height;
  final VoidCallback? onPlay;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;
  final VoidCallback? onRepeat;

  @override
  Widget build(BuildContext context) {
    final bool dark = tone == MushafTone.night;
    final Color gold = dark ? RoyalPalette.goldBright : RoyalPalette.gold;
    final Color emerald = dark ? RoyalPalette.tealSoft : RoyalPalette.teal;
    final Color ink = dark ? const Color(0xFFF5EFE2) : const Color(0xFF2A2318);
    return SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: dark
                ? const <Color>[Color(0xFF1A2321), Color(0xFF101817)]
                : const <Color>[Color(0xFFFDF9EF), Color(0xFFF4ECD8)],
          ),
          border: Border(
            top: BorderSide(color: gold.withValues(alpha: 0.55), width: 1),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: height * 0.20),
          child: Row(
            children: <Widget>[
              // زر التشغيل: دايرة ذهبية وأيقونة زمردية.
              Semantics(
                button: true,
                label: playing ? 'إيقاف' : 'تشغيل',
                child: GestureDetector(
                  onTap: onPlay,
                  child: Container(
                    width: height * 0.62,
                    height: height * 0.62,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[gold, RoyalPalette.goldDeep],
                      ),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: gold.withValues(alpha: 0.35),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: emerald,
                      size: height * 0.40,
                    ),
                  ),
                ),
              ),
              SizedBox(width: height * 0.18),
              // القارئ والسورة والآية الجارية.
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'سورة $surahName · آية ${arabicNumber(ayah)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTheme.titleFont,
                        fontSize: height * 0.21,
                        height: 1.15,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                    SizedBox(height: height * 0.05),
                    Text(
                      reciter,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTheme.uiFont,
                        fontSize: height * 0.16,
                        height: 1.1,
                        color: ink.withValues(alpha: 0.62),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: height * 0.12),
              // الصفحة والجزء والحزب — مكانهم هنا.
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    arabicNumber(pageNumber),
                    style: TextStyle(
                      fontFamily: AppTheme.uiFont,
                      fontSize: height * 0.24,
                      height: 1.0,
                      fontWeight: FontWeight.w700,
                      color: gold,
                    ),
                  ),
                  SizedBox(height: height * 0.04),
                  Text(
                    '$juzName · حزب ${arabicNumber(hizb)}',
                    style: TextStyle(
                      fontFamily: AppTheme.uiFont,
                      fontSize: height * 0.13,
                      height: 1.0,
                      color: ink.withValues(alpha: 0.55),
                    ),
                  ),
                ],
              ),
              SizedBox(width: height * 0.16),
              _IconButton(
                icon: Icons.repeat_rounded,
                color: gold,
                size: height * 0.30,
                onTap: onRepeat,
                label: 'تكرار الآية',
              ),
              _IconButton(
                icon: Icons.skip_previous_rounded,
                color: ink.withValues(alpha: 0.75),
                size: height * 0.34,
                onTap: onPrev,
                label: 'السابق',
              ),
              _IconButton(
                icon: Icons.skip_next_rounded,
                color: ink.withValues(alpha: 0.75),
                size: height * 0.34,
                onTap: onNext,
                label: 'التالي',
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
    required this.color,
    required this.size,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final double size;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Icon(icon, size: size, color: color),
        ),
      ),
    );
  }
}
