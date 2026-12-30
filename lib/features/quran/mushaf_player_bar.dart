// شريط المشغّل أسفل صفحة المصحف: تقدّم التلاوة، التشغيل، القارئ، والتنقّل —
// ورقم الصفحة والجزء والحزب مكانهم هنا بدل تذييل منفصل.
//
// كل سطر من الشريط له ارتفاعه: التقدّم، ثم التشغيل والاسم، ثم أزرار التنقّل.
// الأسماء بتصغر ما بتتقصّش: مفيش ellipsis على اسم قارئ أو سورة.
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
    this.height,
    this.position = 0.18,
    this.elapsed = '٠:٤٢',
    this.total = '٤:١٢',
    this.onPlay,
    this.onPrev,
    this.onNext,
    this.onRepeat,
    this.onSpeed,
  });

  final int pageNumber;
  final String surahName;
  final int ayah;
  final String juzName;
  final int hizb;
  final String reciter;
  final MushafTone tone;
  final bool playing;

  /// ارتفاع الشريط. لو `null` بيملا المساحة المتاحة (بياخد الفراغ كله).
  final double? height;

  /// نسبة التقدّم ٠..١.
  final double position;
  final String elapsed;
  final String total;

  final VoidCallback? onPlay;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;
  final VoidCallback? onRepeat;
  final VoidCallback? onSpeed;

  @override
  Widget build(BuildContext context) {
    final double? fixed = height;
    if (fixed != null) return _bar(context, fixed);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) =>
          _bar(context, c.maxHeight),
    );
  }

  Widget _bar(BuildContext context, double height) {
    final bool dark = tone == MushafTone.night;
    final Color gold = dark ? RoyalPalette.goldBright : RoyalPalette.gold;
    final Color emerald = dark ? RoyalPalette.tealSoft : RoyalPalette.teal;
    final Color ink = dark ? const Color(0xFFF5EFE2) : const Color(0xFF2A2318);
    final double progressRow = height * 0.14;
    final double mainRow = height * 0.50;
    final double controlsRow = height * 0.36;
    return SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: dark
                ? const <Color>[Color(0xFF1A2321), Color(0xFF101817)]
                : const <Color>[Color(0xFFFDF9EF), Color(0xFFF6EEDA)],
          ),
          border: Border(
            top: BorderSide(color: gold.withValues(alpha: 0.55), width: 1),
          ),
        ),
        child: Column(
          children: <Widget>[
            // سطر ١: الوقت والتقدّم.
            SizedBox(
              height: progressRow,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: height * 0.06),
                child: Row(
                  children: <Widget>[
                    Text(elapsed, style: _tiny(gold, height)),
                    SizedBox(width: height * 0.05),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: position,
                          minHeight: height * 0.030,
                          backgroundColor: gold.withValues(alpha: 0.18),
                          valueColor: AlwaysStoppedAnimation<Color>(gold),
                        ),
                      ),
                    ),
                    SizedBox(width: height * 0.05),
                    Text(total, style: _tiny(gold, height)),
                  ],
                ),
              ),
            ),
            // سطر ٢: التشغيل، السورة والآية، القارئ، والصفحة والجزء والحزب.
            SizedBox(
              height: mainRow,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: height * 0.07),
                child: Row(
                  children: <Widget>[
                    // غلاف السورة: مربّع زمردي مدوّر فيه اسم السورة.
                    Container(
                      width: mainRow * 0.62,
                      height: mainRow * 0.62,
                      alignment: Alignment.center,
                      padding: EdgeInsets.all(mainRow * 0.06),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: <Color>[emerald, RoyalPalette.tealSoft],
                        ),
                        borderRadius: BorderRadius.circular(mainRow * 0.14),
                        border: Border.all(
                          color: gold.withValues(alpha: 0.75),
                          width: 1,
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          surahName,
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontFamily: AppTheme.titleFont,
                            fontFamilyFallback: const <String>['Amiri'],
                            fontSize: mainRow * 0.22,
                            height: 1.0,
                            fontWeight: FontWeight.w700,
                            color: gold,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: height * 0.05),
                    Semantics(
                      button: true,
                      label: playing ? 'إيقاف' : 'تشغيل',
                      child: GestureDetector(
                        onTap: onPlay,
                        child: Container(
                          width: height * 0.22,
                          height: height * 0.22,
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
                            playing
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: emerald,
                            size: height * 0.14,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: height * 0.09),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          _fitted(
                            'سورة $surahName · آية ${arabicNumber(ayah)}',
                            ink,
                            height * 0.145,
                            FontWeight.w700,
                          ),
                          SizedBox(height: height * 0.03),
                          _fitted(
                            reciter,
                            ink.withValues(alpha: 0.62),
                            height * 0.115,
                            FontWeight.w400,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: height * 0.06),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Text(
                          arabicNumber(pageNumber),
                          style: TextStyle(
                            fontFamily: AppTheme.uiFont,
                            fontSize: height * 0.16,
                            height: 1.0,
                            fontWeight: FontWeight.w700,
                            color: gold,
                          ),
                        ),
                        SizedBox(height: height * 0.02),
                        Text(
                          '$juzName · حزب ${arabicNumber(hizb)}',
                          style: TextStyle(
                            fontFamily: AppTheme.uiFont,
                            fontSize: height * 0.085,
                            height: 1.0,
                            color: ink.withValues(alpha: 0.55),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // سطر ٣: التنقّل موزّع بالتساوي.
            SizedBox(
              height: controlsRow,
              child: Row(
                children: <Widget>[
                  _Control(
                    icon: Icons.repeat_rounded,
                    label: 'تكرار الآية',
                    color: gold,
                    size: height * 0.15,
                    onTap: onRepeat,
                  ),
                  _Control(
                    icon: Icons.skip_previous_rounded,
                    label: 'السابق',
                    color: ink.withValues(alpha: 0.78),
                    size: height * 0.17,
                    onTap: onPrev,
                  ),
                  _Control(
                    icon: Icons.skip_next_rounded,
                    label: 'التالي',
                    color: ink.withValues(alpha: 0.78),
                    size: height * 0.17,
                    onTap: onNext,
                  ),
                  _Control(
                    icon: Icons.speed_rounded,
                    label: 'سرعة التلاوة',
                    color: ink.withValues(alpha: 0.78),
                    size: height * 0.15,
                    onTap: onSpeed,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  TextStyle _tiny(Color gold, double h) => TextStyle(
        fontFamily: AppTheme.uiFont,
        fontSize: h * 0.085,
        height: 1.0,
        color: gold.withValues(alpha: 0.85),
      );

  /// نص سطر واحد بلا قصّ: لو طال بيصغر، مش بيتقطّع بنقط.
  Widget _fitted(String text, Color color, double size, FontWeight weight) {
    return SizedBox(
      width: double.infinity,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          text,
          maxLines: 1,
          softWrap: false,
          style: TextStyle(
            fontFamily: AppTheme.uiFont,
            fontSize: size,
            height: 1.1,
            fontWeight: weight,
            color: color,
          ),
        ),
      ),
    );
  }
}

class _Control extends StatelessWidget {
  const _Control({
    required this.icon,
    required this.label,
    required this.color,
    required this.size,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Center(child: Icon(icon, size: size, color: color)),
        ),
      ),
    );
  }
}
