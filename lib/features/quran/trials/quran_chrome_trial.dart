// chrome صفحة المصحف: الشريط العلوي التفاعلي وشريط المشغّل السفلي.
//
// دول حوالين صورة الصفحة، مش جزء منها: مابيرسموش نص قرآن ولا زخرفة صفحة،
// فبالتالي مابيتأثروش بقرار «الصفحة صورة مطبوعة». الاتنين عرض بحت (stateless):
// بياخدوا الحالة والكولباكات من برّه، ومابيعملوش أي منطق بأنفسهم.
//
// الهوية: زمردي التطبيق (نفس `MushafOrnament.teal`) + ذهب `Brand.gold`.
//
// فرع تجربة `trial/quran-chrome` — ملف جديد بس، ومفيش أي ملف قائم اتعدّل.
import 'package:material_ui/material_ui.dart';

import '../../../core/arabic_digits.dart';
import '../../../core/brand.dart';

/// ألوان الـchrome: زمردي المصحف من `mushaf_ornament.dart` + ذهب البراند.
abstract final class QuranChromePalette {
  static const Color emerald = Color(0xFF0E3B3A);
  static const Color emeraldSoft = Color(0xFF17514E);
  static const Color emeraldDeep = Color(0xFF082A29);

  /// لون النص والأيقونات على الزمردي.
  static const Color barInk = Color(0xFFF3EFE4);
}

/// الشريط العلوي التفاعلي: بيظهر لما المستخدم يلمس الصفحة.
///
/// أربع أدوات بالترتيب من اليمين: القائمة، الوضع والخلفيات، التجويد، الفواصل.
/// [tajweedOn] بتضوّي زر التجويد لما يكون شغّال.
class QuranTopToolbar extends StatelessWidget {
  const QuranTopToolbar({
    super.key,
    this.onMenu,
    this.onTheme,
    this.onTajweed,
    this.onSeparators,
    this.tajweedOn = false,
    this.margin = const EdgeInsets.fromLTRB(24, 14, 24, 0),
  });

  final VoidCallback? onMenu;
  final VoidCallback? onTheme;
  final VoidCallback? onTajweed;
  final VoidCallback? onSeparators;
  final bool tajweedOn;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          height: 104,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                QuranChromePalette.emeraldSoft,
                QuranChromePalette.emeraldDeep,
              ],
            ),
            border: Border.all(color: Brand.gold.withValues(alpha: 0.85), width: 1.2),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22),
                blurRadius: 26,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              _ToolbarAction(
                icon: Icons.menu_rounded,
                label: 'القائمة',
                onTap: onMenu,
              ),
              _ToolbarAction(
                icon: Icons.brightness_6_rounded,
                label: 'الوضع والخلفيات',
                onTap: onTheme,
              ),
              _ToolbarAction(
                icon: Icons.palette_outlined,
                label: 'التجويد',
                onTap: onTajweed,
                active: tajweedOn,
              ),
              _ToolbarAction(
                icon: Icons.blur_on_rounded,
                label: 'الفواصل',
                onTap: onSeparators,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolbarAction extends StatelessWidget {
  const _ToolbarAction({
    required this.icon,
    required this.label,
    this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final Color tint = active ? Brand.goldBright : QuranChromePalette.barInk;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(7),
              decoration: active
                  ? BoxDecoration(
                      shape: BoxShape.circle,
                      color: Brand.gold.withValues(alpha: 0.18),
                      border: Border.all(
                        color: Brand.gold.withValues(alpha: 0.7),
                      ),
                    )
                  : null,
              child: Icon(icon, size: 26, color: tint),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 18,
                color: tint.withValues(alpha: active ? 1 : 0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// شريط المشغّل السفلي: تقدّم، تشغيل/إيقاف، القارئ، الآية، التكرار، البحث.
///
/// عرض بحت — كل حاجة جاية من برّه: [playing] و[progress] و[reciter] …
class QuranPlayerBar extends StatelessWidget {
  const QuranPlayerBar({
    super.key,
    required this.reciter,
    required this.surahName,
    required this.ayah,
    this.playing = false,
    this.progress = 0,
    this.onPlayPause,
    this.onRepeat,
    this.onSearch,
    this.onSeek,
    this.margin = const EdgeInsets.fromLTRB(24, 0, 24, 24),
  });

  final String reciter;
  final String surahName;
  final int ayah;

  /// ٠..١ — نسبة ما اتلا من الصفحة.
  final double progress;
  final bool playing;
  final VoidCallback? onPlayPause;
  final VoidCallback? onRepeat;
  final VoidCallback? onSearch;
  final ValueChanged<double>? onSeek;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          height: 172,
          padding: const EdgeInsets.fromLTRB(26, 16, 26, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                QuranChromePalette.emeraldSoft,
                QuranChromePalette.emeraldDeep,
              ],
            ),
            border: Border.all(color: Brand.gold.withValues(alpha: 0.85), width: 1.2),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.24),
                blurRadius: 26,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: <Widget>[
              _ProgressLine(progress: progress, onSeek: onSeek),
              const SizedBox(height: 16),
              Expanded(
                child: Row(
                  children: <Widget>[
                    _PlayButton(playing: playing, onTap: onPlayPause),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            reciter,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 26,
                              color: QuranChromePalette.barInk,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '$surahName · الآية ${arabicNumber(ayah)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 19,
                              color: QuranChromePalette.barInk
                                  .withValues(alpha: 0.75),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _BarIcon(icon: Icons.repeat_rounded, onTap: onRepeat),
                    const SizedBox(width: 22),
                    _BarIcon(icon: Icons.search_rounded, onTap: onSearch),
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

class _ProgressLine extends StatelessWidget {
  const _ProgressLine({required this.progress, this.onSeek});

  final double progress;
  final ValueChanged<double>? onSeek;

  @override
  Widget build(BuildContext context) {
    final Widget line = ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: LinearProgressIndicator(
        value: progress.clamp(0.0, 1.0).toDouble(),
        minHeight: 2.5,
        backgroundColor: QuranChromePalette.barInk.withValues(alpha: 0.18),
        valueColor: const AlwaysStoppedAnimation<Color>(Brand.gold),
      ),
    );
    if (onSeek == null) return line;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (TapDownDetails d) {
            final double width = constraints.maxWidth;
            if (width <= 0) return;
            // RTL: التقدّم بيمشي من اليمين للشمال.
            onSeek!((width - d.localPosition.dx) / width);
          },
          child: line,
        );
      },
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({required this.playing, this.onTap});

  final bool playing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: playing ? 'إيقاف مؤقت' : 'تشغيل',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 66,
          height: 66,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black.withValues(alpha: 0.18),
            border: Border.all(
              color: Brand.gold.withValues(alpha: 0.9),
              width: 1.4,
            ),
          ),
          child: Icon(
            playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
            size: 32,
            color: QuranChromePalette.barInk,
          ),
        ),
      ),
    );
  }
}

class _BarIcon extends StatelessWidget {
  const _BarIcon({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(
          icon,
          size: 28,
          color: QuranChromePalette.barInk.withValues(alpha: 0.92),
        ),
      ),
    );
  }
}
