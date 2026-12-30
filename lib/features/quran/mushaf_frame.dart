import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import '../../core/strings.dart';
import '../../theme/app_theme.dart';
import 'mushaf_ornament.dart';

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
  });

  final int pageNumber;
  final Widget child;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color gold = theme.colorScheme.secondary;
    return CustomPaint(
      painter: const MushafBorderPainter(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(26, 22, 26, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (header != null) header!,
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
      ),
    );
  }
}

/// إطار الصفحة: شريط عريض على الحواف الأربعة بزخرفة معيّنات متكرّرة،
/// وخط رفيع جواه، وزخرفة في الأركان.
class _PageBorderPainter extends CustomPainter {
  const _PageBorderPainter(this.gold);

  final Color gold;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect full = Rect.fromLTWH(0.5, 0.5, size.width - 1, size.height - 1);
    final Paint band = Paint()..color = gold.withValues(alpha: 0.14);
    final Paint bandEdge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = gold.withValues(alpha: 0.7);
    final Paint thin = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..color = gold.withValues(alpha: 0.45);

    const double bandWidth = 13;
    final RRect outer = RRect.fromRectAndRadius(full, const Radius.circular(6));
    canvas.drawRRect(outer.deflate(0.5), band);
    canvas.drawRRect(outer.deflate(0.5), bandEdge);
    canvas.drawRRect(outer.deflate(bandWidth), thin);

    final Paint motif = Paint()..color = gold.withValues(alpha: 0.55);
    const double d = 3.0;
    const double inset = bandWidth / 2;
    for (double x = full.left + 14; x < full.right - 14; x += 18) {
      _diamond(canvas, Offset(x, full.top + inset), d, motif);
      _diamond(canvas, Offset(x, full.bottom - inset), d, motif);
    }
    for (double y = full.top + 14; y < full.bottom - 14; y += 18) {
      _diamond(canvas, Offset(full.left + inset, y), d, motif);
      _diamond(canvas, Offset(full.right - inset, y), d, motif);
    }

    final Paint corner = Paint()..color = gold.withValues(alpha: 0.75);
    for (final Offset o in <Offset>[
      Offset(full.left + inset, full.top + inset),
      Offset(full.right - inset, full.top + inset),
      Offset(full.left + inset, full.bottom - inset),
      Offset(full.right - inset, full.bottom - inset),
    ]) {
      _diamond(canvas, o, 4.6, corner);
    }
  }

  void _diamond(Canvas canvas, Offset c, double d, Paint paint) {
    final Path path = Path()
      ..moveTo(c.dx, c.dy - d)
      ..lineTo(c.dx + d, c.dy)
      ..lineTo(c.dx, c.dy + d)
      ..lineTo(c.dx - d, c.dy)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_PageBorderPainter oldDelegate) => oldDelegate.gold != gold;
}
