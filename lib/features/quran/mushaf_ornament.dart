import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import 'mushaf_style.dart';
import '../../core/brand.dart';

/// زخرفة صفحة المصحف: إطار هندسي عريض، خرطوشة اسم السورة، وردة رقم الآية،
/// والشريط السفلي. الرسم كله هنا بـ`CustomPaint` — مفيش أي صورة أو أصل
/// خارجي، والوحدات الهندسية محسوبة بدوال نقية تقدر تتختبر لوحدها.

/// ألوان الإطار: أخضر مزرق غامق + ذهبي الهوية.
class MushafPalette {
  const MushafPalette._();

  static const Color teal = Color(0xFF0E3B3A);
  static const Color tealSoft = Color(0xFF17514E);
  static const Color gold = Brand.gold;
  static const Color cream = Color(0xFFF7F1E1);
}

/// مراكز وحدات المعيّنات على حواف الإطار — دالة نقية قابلة للاختبار.
///
/// [rect] مستطيل الإطار، [inset] بعد الوحدة عن الحافة، [spacing] المسافة
/// بين وحدتين متتاليتين، [skip] أقل مسافة من الأركان.
List<Offset> edgeUnits(
  Rect rect, {
  required double inset,
  required double spacing,
  double skip = 16,
}) {
  final List<Offset> out = <Offset>[];
  if (spacing <= 0) return out;
  for (double x = rect.left + skip; x <= rect.right - skip; x += spacing) {
    out.add(Offset(x, rect.top + inset));
    out.add(Offset(x, rect.bottom - inset));
  }
  for (double y = rect.top + skip; y <= rect.bottom - skip; y += spacing) {
    out.add(Offset(rect.left + inset, y));
    out.add(Offset(rect.right - inset, y));
  }
  return out;
}

/// مسار وردة رقم الآية: بتلات دائرية حول مركز، والمسار بيحيط بالبتلات.
Path rosettePath(Offset center, double radius, {int petals = 8}) {
  final Path path = Path();
  final int steps = petals * 24;
  for (int i = 0; i <= steps; i++) {
    final double t = (i / steps) * 2 * math.pi;
    final double wobble = 0.82 + 0.18 * math.cos(petals * t);
    final Offset p = center + Offset(math.cos(t), math.sin(t)) * radius * wobble;
    if (i == 0) {
      path.moveTo(p.dx, p.dy);
    } else {
      path.lineTo(p.dx, p.dy);
    }
  }
  path.close();
  return path;
}

/// مسار معيّن حول مركز.
Path diamondPath(Offset center, double half) {
  return Path()
    ..moveTo(center.dx, center.dy - half)
    ..lineTo(center.dx + half, center.dy)
    ..lineTo(center.dx, center.dy + half)
    ..lineTo(center.dx - half, center.dy)
    ..close();
}

/// إطار الصفحة: شريط أخضر مزرق عريض على الحواف، وحدات ذهبية متكرّرة،
/// خط ذهبي رفيع من الداخل، ووحدات أكبر في الأركان.
class MushafBorderPainter extends CustomPainter {
  const MushafBorderPainter({
    this.band = 16,
    this.spacing = 20,
    this.bandColour = MushafPalette.teal,
    this.lineColour = MushafPalette.gold,
  });

  final double band;
  final double spacing;

  /// لون شريط الحواف والخطوط. بييجي من اللغة البصرية المختارة: قبل كده
  /// كان ثابت، فالتلات لغات (زمردي/تذهيب/بسيط) بيرسموا نفس الإطار بالظبط
  /// والاختيار مش بيفرق في حاجة.
  final Color bandColour;
  final Color lineColour;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect full = Rect.fromLTWH(0.5, 0.5, size.width - 1, size.height - 1);
    final RRect outer = RRect.fromRectAndRadius(full, const Radius.circular(4));

    // الشريط الأخضر على الحواف بس. الرسم بمسار even-odd عشان الداخل يفضل
    // شفاف وورق الصفحة يبان من تحته — لو اتلوّن مستطيل كامل، الصفحة كلها
    // تبقى خضراء والنص الأسود ما يتقريش.
    final Path bandPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRRect(outer)
      ..addRRect(
        RRect.fromRectAndRadius(
          full.deflate(band),
          const Radius.circular(2),
        ),
      );
    canvas.drawPath(bandPath, Paint()..color = bandColour);
    // حدّ ذهبي خارجي وداخلي.
    canvas.drawRRect(
      outer.deflate(0.6),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = lineColour,
    );
    canvas.drawRRect(
      outer.deflate(band),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = lineColour.withValues(alpha: 0.85),
    );
    canvas.drawRRect(
      outer.deflate(band + 3),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6
        ..color = lineColour.withValues(alpha: 0.45),
    );

    // وحدات ذهبية على الحواف.
    final Paint unit = Paint()..color = lineColour.withValues(alpha: 0.85);
    for (final Offset o in edgeUnits(
      full,
      inset: band / 2,
      spacing: spacing,
      skip: band + 8,
    )) {
      canvas.drawPath(diamondPath(o, band * 0.22), unit);
    }

    // أركان: وحدة أكبر.
    final Paint corner = Paint()..color = MushafPalette.gold;
    for (final Offset o in <Offset>[
      Offset(full.left + band / 2, full.top + band / 2),
      Offset(full.right - band / 2, full.top + band / 2),
      Offset(full.left + band / 2, full.bottom - band / 2),
      Offset(full.right - band / 2, full.bottom - band / 2),
    ]) {
      canvas.drawPath(diamondPath(o, band * 0.34), corner);
    }
  }

  @override
  bool shouldRepaint(MushafBorderPainter oldDelegate) =>
      oldDelegate.band != band || oldDelegate.spacing != spacing;
}

/// خرطوشة اسم السورة: شريط زخرفي عريض من أول الإطار لآخره، الاسم في نصّه
/// بين زخرفتين، وتحته سطر «مكية · عدد الآيات».
/// كود اسم السورة في خط QUL. الخط مش خط نص عربي: كل اسم سورة شكل واحد،
/// والخط بيوصله عن طريق «وصلة» (ligature) اسمها `surah001`..`surah114`،
/// و«سُورَةُ» جزء من الشكل.
///
/// **مش** `U+E000 + الرقم`: منطقة PUA في الخط ده ناقصة وغير منتظمة
/// (مثلاً E066 فاضي، والتكاثر عند E102)، فالوصلة هي الطريقة الكاملة.
String surahNameGlyph(int surahNumber) {
  assert(surahNumber >= 1 && surahNumber <= 114, 'رقم سورة خارج ١..١١٤');
  return 'surah${surahNumber.toString().padLeft(3, '0')}';
}

class SurahCartouche extends StatelessWidget {
  const SurahCartouche({
    super.key,
    required this.name,
    required this.ayahCount,
    required this.isMeccan,
    this.surahNumber,
    this.compact = false,
    this.slotHeight,
  });

  final String name;
  final int ayahCount;
  final bool isMeccan;

  /// رقم السورة (١..١١٤). لو موجود، الاسم بيتكتب بشكل الخط الجاهز.
  final int? surahNumber;

  /// نسخة مضغوطة: بتحط الخرطوشة في خانة سطر واحدة في صفحة المصحف.
  final bool compact;

  /// ارتفاع الخانة المتاحة. لو موجود، مقاسات الخرطوشة بتتحسب منه عشان
  /// تدخل جوّاه بالظبط بدل ما تعمل طفح.
  final double? slotHeight;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final double? slot = slotHeight;
    if (slot != null) {
      return _band(slot);
    }
    return Container(
      margin: EdgeInsets.only(bottom: compact ? 0 : 10),
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      decoration: BoxDecoration(
        color: MushafPalette.teal,
        border: Border.all(color: MushafPalette.gold.withValues(alpha: 0.9)),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              _rule(),
              const SizedBox(width: 8),
              if (surahNumber != null)
                Text(
                  surahNameGlyph(surahNumber!),
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(
                    fontFamily: 'SurahName',
                    fontFamilyFallback: <String>['Amiri'],
                    fontSize: 26,
                    height: 1.0,
                    color: MushafPalette.gold,
                  ),
                )
              else
                Text(
                  name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: MushafPalette.gold,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
              const SizedBox(width: 8),
              _rule(),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            _subtitle,
            style: theme.textTheme.labelSmall?.copyWith(
              color: MushafPalette.gold.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }

  String get _subtitle =>
      '${isMeccan ? 'مكية' : 'مدنية'} · ${arabicNumber(ayahCount)} آية';

  /// الخرطوشة في خانة سطر واحدة جوه صفحة المصحف: الاسم هو البطل وبيملا
  /// ارتفاع الشريط، وسطر «مدنية · ٦٤ آية» صغير تحته.
  ///
  /// النص بيترسم أطول من الخانة عن طريق `OverflowBox`: شكل الثلث بيبان
  /// بحجمه من غير ما الـColumn تعمل طفح، لأن `OverflowBox` بتسيب الرسم
  /// بره الصندوق بدل خطوط التحذير.
  Widget _band(double slot) {
    final String? glyph =
        surahNumber == null ? null : surahNameGlyph(surahNumber!);
    final String text = glyph ?? name;
    return SizedBox(
      height: slot,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: slot * 0.08,
          vertical: slot * 0.02,
        ),
        decoration: BoxDecoration(
          color: MushafPalette.teal,
          border: Border.all(
            color: MushafPalette.gold.withValues(alpha: 0.9),
          ),
          borderRadius: BorderRadius.circular(3),
        ),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints c) {
            final TextStyle style = TextStyle(
              fontFamily: 'SurahName',
              fontFamilyFallback: const <String>['Amiri'],
              fontSize: slot * 0.95,
              height: 1.0,
              color: MushafPalette.gold,
            );
            double size = style.fontSize!;
            if (c.maxWidth > 0) {
              final TextPainter tp = TextPainter(
                text: TextSpan(text: text, style: style),
                textDirection: TextDirection.rtl,
                maxLines: 1,
              )..layout();
              if (tp.width > c.maxWidth && tp.width > 0) {
                size *= c.maxWidth / tp.width;
              }
            }
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: OverflowBox(
                    minHeight: 0,
                    maxHeight: double.infinity,
                    alignment: Alignment.center,
                    child: Text(
                      text,
                      textDirection: TextDirection.rtl,
                      maxLines: 1,
                      softWrap: false,
                      style: style.copyWith(fontSize: size),
                    ),
                  ),
                ),
                Text(
                  _subtitle,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    fontSize: slot * 0.14,
                    height: 1.0,
                    color: MushafPalette.gold.withValues(alpha: 0.92),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _rule() => Expanded(
        child: Container(
          height: 1,
          color: MushafPalette.gold.withValues(alpha: 0.7),
        ),
      );
}

/// وردة رقم الآية: شكل زخرفي والرقم في نصّه، بحجم مقروء من بعيد.
class AyahRosette extends StatelessWidget {
  const AyahRosette({super.key, required this.number, required this.size});

  final int number;
  final double size;

  @override
  Widget build(BuildContext context) {
    final double box = size * 1.5;
    return SizedBox(
      width: box,
      height: box,
      child: CustomPaint(
        painter: _RosettePainter(),
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(box * 0.22),
            child: FittedBox(
              fit: BoxFit.contain,
              child: Text(
                arabicNumber(number),
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontSize: size * 0.55,
                  height: 1.0,
                  fontWeight: FontWeight.w700,
                  color: MushafPalette.teal,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RosettePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = size.shortestSide / 2 - 0.5;
    final Path outer = rosettePath(center, radius);
    canvas.drawPath(outer, Paint()..color = MushafPalette.gold.withValues(alpha: 0.95));
    canvas.drawPath(
      rosettePath(center, radius * 0.82),
      Paint()..color = MushafPalette.cream,
    );
    canvas.drawPath(
      rosettePath(center, radius * 0.82),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = MushafPalette.gold,
    );
  }

  @override
  bool shouldRepaint(_RosettePainter oldDelegate) => false;
}

/// عنصر في دليل ألوان التجويد أسفل الصفحة.
class MushafLegendItem {
  const MushafLegendItem(this.label, this.color);

  final String label;
  final Color color;
}

/// الشريط السفلي الثابت: الجزء والحزب والسورة على الجانبين، ورقم الصفحة
/// كبير في النص، ودليل ألوان التجويد فوقه في صفّين.
class MushafBottomBar extends StatelessWidget {
  const MushafBottomBar({
    super.key,
    required this.pageNumber,
    required this.surahName,
    required this.juz,
    required this.hizb,
    required this.legend,
    this.style = MushafStyle.emerald,
  });

  final int pageNumber;
  final String surahName;
  final int juz;
  final int hizb;
  final List<MushafLegendItem> legend;
  final MushafStyle style;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextStyle small = theme.textTheme.labelSmall?.copyWith(
          color: style.barText,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ) ??
        TextStyle(fontSize: 10, color: style.barText);
    return Container(
      decoration: BoxDecoration(
        color: style.barColor,
        border: Border(
          top: BorderSide(color: style.hairline.withValues(alpha: 0.85)),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (legend.isNotEmpty) _Legend(legend: legend, style: small),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'الجزء ${arabicNumber(juz)} · الحزب ${arabicNumber(hizb)}',
                  style: small,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
                decoration: BoxDecoration(
                  border: Border.symmetric(
                    horizontal: BorderSide(
                      color: style.hairline.withValues(alpha: 0.9),
                    ),
                  ),
                ),
                child: Text(
                  arabicNumber(pageNumber),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: style.barAccent,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  surahName,
                  textAlign: TextAlign.left,
                  style: small,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.legend, required this.style});

  final List<MushafLegendItem> legend;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    // صفّان: نص القايمة فوق، والنص التاني تحته.
    final int half = (legend.length / 2).ceil();
    return Column(
      children: <Widget>[
        _row(legend.take(half).toList()),
        _row(legend.skip(half).toList()),
      ],
    );
  }

  Widget _row(List<MushafLegendItem> items) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        for (final MushafLegendItem item in items)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: item.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 3),
                Text(item.label, style: style.copyWith(fontSize: 8.5)),
              ],
            ),
          ),
      ],
    );
  }
}
