import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import '../../core/strings.dart';
import '../../theme/app_theme.dart';
import 'mushaf_ornament.dart';
import 'mushaf_style.dart';

/// إطار صفحة: خطّان ذهبيان رقيقان وأربع زخارف في الزوايا.
///
/// ده إطار زخرفي حوالين النص فقط. التخطيط جواه مبرَّر (justified) ومبني
/// على بدايات صفحات المصحف، مش على بيانات سطور المطبوع، فما بيدّعيش إنه
/// نسخة مطابقة لمصحف مطبوع.
class MushafFrame extends StatelessWidget {
  const MushafFrame({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 18, 16, 14),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final Color gold = Theme.of(context).colorScheme.secondary;
    return CustomPaint(
      painter: _FramePainter(gold),
      child: Padding(padding: padding, child: child),
    );
  }
}

class _FramePainter extends CustomPainter {
  const _FramePainter(this.gold);

  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint outer = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..color = gold.withValues(alpha: 0.55);
    final Paint inner = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..color = gold.withValues(alpha: 0.32);
    final Rect full = Rect.fromLTWH(0.5, 0.5, size.width - 1, size.height - 1);
    const Radius radius = Radius.circular(14);
    canvas.drawRRect(RRect.fromRectAndRadius(full, radius), outer);
    canvas.drawRRect(
      RRect.fromRectAndRadius(full.deflate(5), const Radius.circular(11)),
      inner,
    );

    // زخرفة الزوايا: معيّن صغير على كل زاوية.
    final Paint fill = Paint()..color = gold.withValues(alpha: 0.65);
    const double d = 4.2;
    for (final Offset corner in <Offset>[
      Offset(full.left + 9, full.top + 9),
      Offset(full.right - 9, full.top + 9),
      Offset(full.left + 9, full.bottom - 9),
      Offset(full.right - 9, full.bottom - 9),
    ]) {
      final Path diamond = Path()
        ..moveTo(corner.dx, corner.dy - d)
        ..lineTo(corner.dx + d, corner.dy)
        ..lineTo(corner.dx, corner.dy + d)
        ..lineTo(corner.dx - d, corner.dy)
        ..close();
      canvas.drawPath(diamond, fill);
    }
  }

  @override
  bool shouldRepaint(_FramePainter oldDelegate) => oldDelegate.gold != gold;
}

/// ترويسة السورة: الاسم وعدد الآيات ومكية/مدنية بين خطّين ذهبيين.
class SurahHeaderOrnament extends StatelessWidget {
  const SurahHeaderOrnament({
    super.key,
    required this.name,
    required this.ayahCount,
    required this.isMeccan,
  });

  final String name;
  final int ayahCount;
  final bool isMeccan;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color gold = theme.colorScheme.secondary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              _rule(gold),
              const SizedBox(width: 8),
              Icon(Icons.diamond_outlined, size: 12, color: gold),
              const SizedBox(width: 6),
              Text(
                name,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontFamily: AppTheme.textFont,
                  fontWeight: FontWeight.w700,
                  color: gold,
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.diamond_outlined, size: 12, color: gold),
              const SizedBox(width: 8),
              _rule(gold),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${isMeccan ? S.meccan : S.medinan} · '
            '${arabicNumber(ayahCount)} ${S.ayahWord}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: gold.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rule(Color gold) => Expanded(
    child: Container(
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[gold.withValues(alpha: 0.0), gold.withValues(alpha: 0.55)],
        ),
      ),
    ),
  );
}


/// صفحة مصحف كاملة: إطار هندسي عريض ملاصق للحواف، ترويسة اختيارية،
/// المحتوى في النص، ورقم الصفحة تحت. كل صفحة بتاخد الشاشة كلها.
class MushafPageView extends StatelessWidget {
  const MushafPageView({
    super.key,
    required this.pageNumber,
    required this.child,
    this.header,
    this.showFrame = true,
    this.reservedRight = 0,
    this.bare = false,
    this.style,
  }) : assert(
          !(bare && !showFrame),
          'showFrame مالهاش معنى على صفحة صورة: الصورة بتحمل إطارها المطبوع، '
          'فتمرير false مع bare:true يَعِد بشيء لا تنفّذه الشاشة.',
        );

  final int pageNumber;
  final Widget child;
  final Widget? header;

  /// لما يتقفل: مفيش زخرفة على الحواف، والنص بياخد العرض كله.
  final bool showFrame;

  /// الصفحة جاهزة بصورتها: مفيش هامش ولا رقم تحت، الصورة بتملأ المكان
  /// والرقم جواها في خرطوشته.
  final bool bare;

  /// مساحة محجوزة على اليمين (للشريط الجانبي) عشان النص ما يمشيش تحته.
  final double reservedRight;

  /// اللغة البصرية: بتحكم لون شريط الإطار وخطوطه. من غيرها الإطار بياخد
  /// لون واحد لكل اللغات.
  final MushafStyle? style;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color gold = theme.colorScheme.secondary;
    if (bare) {
      return Padding(
        padding: EdgeInsets.only(right: reservedRight),
        child: child,
      );
    }
    final Widget page = Padding(
      padding: showFrame
          ? EdgeInsets.fromLTRB(26, 22, 26 + reservedRight, 16)
          : EdgeInsets.fromLTRB(2, 8, 2 + reservedRight, 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ?header,
          Expanded(child: child),
          const SizedBox(height: 4),
          Center(
            child: Text(
              arabicNumber(pageNumber),
              style: theme.textTheme.labelSmall?.copyWith(
                color: gold.withValues(alpha: 0.85),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (!showFrame) {
      return page;
    }
    return CustomPaint(
      painter: MushafBorderPainter(
        bandColour: style?.barColor ?? MushafPalette.teal,
        lineColour: style?.barAccent ?? MushafPalette.gold,
      ),
      child: page,
    );
  }
}


/// شريط أيقونات رأسي عايم جوه الإطار: مصحف / نص / تفسير / بحث / تمرير / مقسم.
///
/// واجهة بس في المرحلة دي: الاختيار بيتسجّل وبيلوّن الأيقونة، والأوضاع
/// نفسها لسه مش مبنية. بيتقفل من مفتاح showSideRail في شاشة القراءة.
class MushafSideRail extends StatelessWidget {
  const MushafSideRail({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.paper,
  });

  final int selected;
  final ValueChanged<int> onSelect;
  final Color? paper;

  static const List<({IconData icon, String label})> items =
      <({IconData icon, String label})>[
    (icon: Icons.menu_book, label: S.railMushaf),
    (icon: Icons.notes, label: S.railText),
    (icon: Icons.auto_stories, label: S.railTafsir),
    (icon: Icons.search, label: S.railSearch),
    (icon: Icons.play_circle_outline, label: S.railAutoScroll),
    (icon: Icons.view_column, label: S.railSplit),
  ];

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color gold = theme.colorScheme.secondary;
    return Material(
      type: MaterialType.transparency,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 3),
        decoration: BoxDecoration(
          color: (paper ?? theme.colorScheme.surface).withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: gold.withValues(alpha: 0.30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (int i = 0; i < items.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Semantics(
                  button: true,
                  selected: i == selected,
                  label: items[i].label,
                  child: InkResponse(
                    radius: 17,
                    onTap: () => onSelect(i),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: i == selected
                            ? gold.withValues(alpha: 0.16)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        items[i].icon,
                        size: 19,
                        color: i == selected
                            ? gold
                            : gold.withValues(alpha: 0.62),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
