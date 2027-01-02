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
    required this.onSurahIndex,
    required this.onPageJump,
    required this.onShare,
    this.style = MushafStyle.emerald,
  });

  final int pageNumber;
  final double progress;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onPlay;
  final VoidCallback onBookmark;
  final VoidCallback onSurahIndex;
  final VoidCallback onPageJump;
  final VoidCallback onShare;
  final MushafStyle style;

  @override
  Widget build(BuildContext context) {
    // شريط أخضر غامق رفيع قاعد على الصفحة (مش عايم فوق النص): خمسة أزرار
    // جواه — تشغيل، علامة، تطبيقات، مشاركة/تنزيل، بحث — وتحته سطر الأسهم
    // للسابق والتالي ورقم الصفحة في النص. الصفحة بتحجز مساحته من فوق
    // (kMushafChromeBottom) فمفيش حاجة بتتغطى.
    const Color barColor = Color(0xFF14442F);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            height: 46,
            decoration: BoxDecoration(
              color: barColor,
              borderRadius: BorderRadius.circular(15),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0x22000000),
                  blurRadius: 10,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                // الخمسة اللي القارئ بيعملهم وهو بيقرا: يسمع، يحفظ مكانه،
                // يقفز لصفحة، يشارك، يروح لسورة. مفيش زرار سادس.
                _NavIcon(
                  icon: Icons.play_arrow_rounded,
                  onTap: onPlay,
                  tooltip: 'استماع',
                ),
                _NavIcon(
                  icon: Icons.bookmark_border_rounded,
                  onTap: onBookmark,
                  tooltip: 'علامة',
                ),
                _NavIcon(
                  icon: Icons.numbers_rounded,
                  onTap: onPageJump,
                  tooltip: 'انتقال إلى صفحة',
                ),
                _NavIcon(
                  icon: Icons.ios_share_rounded,
                  onTap: onShare,
                  tooltip: 'مشاركة',
                ),
                _NavIcon(
                  icon: Icons.menu_book_rounded,
                  onTap: onSurahIndex,
                  tooltip: 'فهرس السور',
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 26,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                _ArrowButton(
                  icon: Icons.chevron_right_rounded,
                  onTap: onPrevious,
                  tooltip: 'السابقة',
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    'صفحة ${arabicNumber(pageNumber)}',
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 11.5,
                      height: 1,
                      fontWeight: FontWeight.w600,
                      color: barColor,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
                _ArrowButton(
                  icon: Icons.chevron_left_rounded,
                  onTap: onNext,
                  tooltip: 'التالية',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// زر داخل الشريط الأخضر: أيقونة عاجية على أخضر غامق.
class _NavIcon extends StatelessWidget {
  const _NavIcon({required this.icon, required this.onTap, this.tooltip});

  final IconData icon;
  final VoidCallback onTap;

  /// اسم الزرار — قارئ مش شايف أيقونة بيعرف يعمل إيه من غير تخمين.
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final Widget button = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Icon(icon, size: 22, color: const Color(0xFFF3EBD2)),
      ),
    );
    final String? label = tooltip;
    if (label == null) return button;
    return Tooltip(message: label, child: button);
  }
}

/// سهم تنقّل تحت الشريط، رفيع وبلون الشريط نفسه.
class _ArrowButton extends StatelessWidget {
  const _ArrowButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Icon(icon, size: 22, color: const Color(0xFF14442F)),
        ),
      ),
    );
  }
}
