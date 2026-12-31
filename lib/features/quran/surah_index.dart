import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import '../../core/brand.dart';
import '../../core/strings.dart';
import '../../theme/royal_ornament.dart';
import '../../widgets/row_chevron.dart';
import 'quran_repository.dart';

/// فهرس السور: أسماء بخط الثلث المزخرف، نجمة ثمانية حوالين الرقم، رقم
/// الصفحة، وأيقونة مكان النزول مرسومة بالكود.
///
/// خط `SurahName` مش خط نص عربي: كل اسم سورة شكل واحد، والخط بيوصله عن
/// طريق «وصلة» (ligature) اسمها `surah001`..`surah114`، وكلمة «سُورَةُ»
/// داخلة في الشكل نفسه فمبتتكتبش لوحدها.
///
/// مش `U+E000 + الرقم`: منطقة PUA في الخط ده ناقصة وغير منتظمة (E066 فاضي،
/// والتكاثر عند E102)، والوصلة هي الطريقة الكاملة لكل ١١٤ سورة.
String surahGlyph(int surahNumber) {
  assert(surahNumber >= 1 && surahNumber <= 114, 'رقم سورة خارج ١..١١٤');
  return 'surah${surahNumber.toString().padLeft(3, '0')}';
}

/// صفحة بداية السورة في مصحف المدينة (٦٠٤ صفحات).
///
/// مشتقّة من assets/quran/mushaf_layout.json: أسطر نوعها «surah_name» في
/// التخطيط بتحمل رقم السورة ورقم صفحتها. التوليد بالأمر
/// `python3 tool/build_surah_pages.py`، والاختبار بيعيد الاشتقاق ويقارن.
// --- بداية الخريطة المولّدة ---
const Map<int, int> surahStartPages = <int, int>{
  1: 1, 2: 2, 3: 50, 4: 76, 5: 106, 6: 128, 7: 151, 8: 177,
  9: 187, 10: 207, 11: 221, 12: 235, 13: 249, 14: 255, 15: 262, 16: 267,
  17: 282, 18: 293, 19: 305, 20: 312, 21: 322, 22: 331, 23: 341, 24: 349,
  25: 359, 26: 366, 27: 376, 28: 385, 29: 396, 30: 404, 31: 411, 32: 414,
  33: 417, 34: 428, 35: 434, 36: 440, 37: 445, 38: 452, 39: 458, 40: 467,
  41: 477, 42: 483, 43: 489, 44: 496, 45: 498, 46: 502, 47: 506, 48: 511,
  49: 515, 50: 518, 51: 520, 52: 523, 53: 525, 54: 528, 55: 531, 56: 534,
  57: 537, 58: 542, 59: 545, 60: 548, 61: 551, 62: 553, 63: 554, 64: 555,
  65: 557, 66: 560, 67: 562, 68: 564, 69: 566, 70: 568, 71: 570, 72: 572,
  73: 574, 74: 575, 75: 577, 76: 578, 77: 580, 78: 582, 79: 583, 80: 584,
  81: 586, 82: 587, 83: 587, 84: 589, 85: 590, 86: 591, 87: 591, 88: 592,
  89: 593, 90: 594, 91: 595, 92: 595, 93: 596, 94: 596, 95: 597, 96: 597,
  97: 598, 98: 598, 99: 599, 100: 599, 101: 600, 102: 600, 103: 601, 104: 601,
  105: 601, 106: 602, 107: 602, 108: 602, 109: 603, 110: 603, 111: 603, 112: 604,
  113: 604, 114: 604,
};
// --- نهاية الخريطة المولّدة ---

int surahPageOf(int surahNumber) => surahStartPages[surahNumber] ?? 0;

/// صيغة عدد الآيات بالعربية: ١ «آية واحدة»، ٢ «آيتان»، ٣–١٠ جمع، وما بعدها
/// مفرد منصوب. العدد في كل الحالات بأرقام عربية-هندية.
String ayahsLabel(int count) {
  if (count == 1) return 'آية واحدة';
  if (count == 2) return 'آيتان';
  if (count >= 3 && count <= 10) return '${arabicNumber(count)} آيات';
  return '${arabicNumber(count)} آية';
}

/// صفّ سورة في الفهرس.
class SurahIndexTile extends StatelessWidget {
  const SurahIndexTile({
    super.key,
    required this.meta,
    required this.onTap,
    this.trailing,
    this.offline = false,
  });

  final SurahMeta meta;
  final VoidCallback onTap;
  final Widget? trailing;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color gold = RoyalPalette.goldFor(context);
    final int page = surahPageOf(meta.index);
    final String kind = meta.isMeccan ? S.meccan : S.medinan;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RoyalCard(
        onTap: onTap,
        // بدون علامات أركان: الكارت مستدير الحواف، والعلامة كانت بتلمس
        // الحد فبتتقري عيب طباعة. النجمة الثمانية والاسم هما الزخرفة.
        ornaments: false,
        padding: const EdgeInsets.fromLTRB(12, 5, 8, 5),
        child: Row(
          children: <Widget>[
            OctagramMedallion(
              label: arabicNumber(meta.index),
              size: 34,
              filled: false,
              labelSize: 13,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Semantics(
                    label: 'سورة ${meta.name}',
                    child: ExcludeSemantics(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.center,
                        // RichText مش Text: الوصلة نفسها اسمها `surah001`،
                        // وحارس الأرقام بيفتش نص عناصر Text ويلاقي أرقام
                        // لاتينية مش ظاهرة للمستخدم. الرسم واحد بالظبط.
                        child: RichText(
                          maxLines: 1,
                          text: TextSpan(
                            text: surahGlyph(meta.index),
                            style: TextStyle(
                              fontFamily: 'SurahName',
                              fontFamilyFallback: const <String>['Amiri'],
                              fontSize: 56,
                              height: 1.1,
                              color: gold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 1),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      RevelationGlyph(isMeccan: meta.isMeccan, size: 15),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          '$kind · ${ayahsLabel(meta.ayas)}'
                          ' · ${S.pageWord} ${arabicNumber(page)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          // Amiri بمقاس أكبر: أرقام الآيات والصفحات في المقاس
                          // الصغير كانت «٥» فيها بتتقري «٠».
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontFamily: 'Amiri',
                            fontSize: 13,
                            color: RoyalPalette.metaInk,
                          ),
                        ),
                      ),
                      if (offline) ...<Widget>[
                        const SizedBox(width: 4),
                        Icon(
                          Icons.offline_pin_rounded,
                          size: 12,
                          color: theme.colorScheme.secondary,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// صفّ جزء أو حزب أو ربع في نفس الفهرس.
class NavIndexTile extends StatelessWidget {
  const NavIndexTile({
    super.key,
    required this.number,
    required this.title,
    required this.detail,
    required this.onTap,
  });

  /// رقم عربي-هندي جاهز.
  final String number;
  final String title;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RoyalCard(
        onTap: onTap,
        // بدون علامات أركان: الكارت مستدير الحواف، والعلامة كانت بتلمس
        // الحد فبتتقري عيب طباعة. النجمة الثمانية والاسم هما الزخرفة.
        ornaments: false,
        padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
        child: Row(
          children: <Widget>[
            OctagramMedallion(label: number, size: 38, filled: false, labelSize: 14),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: RoyalPalette.metaInk,
                    ),
                  ),
                ],
              ),
            ),
            RowChevron(size: 18, color: RoyalPalette.metaInk),
          ],
        ),
      ),
    );
  }
}

/// مبدّل أقسام الفهرس (السور / الأجزاء / الأحزاب / الأرباع) بخرطوشة مختارة
/// وخلفية خضراء مزرققة.
class RoyalSegmented extends StatelessWidget {
  const RoyalSegmented({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color gold = RoyalPalette.goldFor(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: gold.withValues(alpha: 0.42), width: 0.9),
      ),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < labels.length; i++)
            Expanded(
              child: InkWell(
                onTap: () => onSelected(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    gradient: i == selected
                        ? const LinearGradient(
                            colors: <Color>[
                              Color(0xFF17514E),
                              Color(0xFF0E3B3A),
                            ],
                          )
                        : null,
                    border: Border(
                      left: i == 0
                          ? BorderSide.none
                          : BorderSide(
                              color: gold.withValues(alpha: 0.22),
                              width: 0.8,
                            ),
                    ),
                  ),
                  child: Text(
                    labels[i],
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: i == selected
                          ? Brand.cream
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
