import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// خلفيات شاشة الأذان: كلها مرسومة بالكود بهوية التطبيق الذهبية، فمفيش
/// صور ولا رخص ولا سؤال عن مصدر.
class AdhanBackground {
  const AdhanBackground({required this.id, required this.name});

  final String id;
  final String name;
}

const List<AdhanBackground> adhanBackgrounds = <AdhanBackground>[
  AdhanBackground(id: 'star', name: 'نجوم ثمانية'),
  AdhanBackground(id: 'arch', name: 'أقواس'),
  AdhanBackground(id: 'dome', name: 'قبة ومنارات'),
  AdhanBackground(id: 'plain', name: 'سادة'),
];

AdhanBackground adhanBackgroundById(String? id) {
  for (final AdhanBackground background in adhanBackgrounds) {
    if (background.id == id) return background;
  }
  return adhanBackgrounds.first;
}

/// الخلفية نفسها: تدرّج بلون الهوية + الرسم المختار.
class AdhanBackdrop extends StatelessWidget {
  const AdhanBackdrop({super.key, required this.backgroundId, this.child});

  final String backgroundId;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool dark = theme.brightness == Brightness.dark;
    final Color base = dark ? const Color(0xFF14110C) : const Color(0xFFFBF7EF);
    final Color gold = theme.colorScheme.secondary;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color.alphaBlend(gold.withValues(alpha: dark ? 0.16 : 0.10), base),
            base,
            Color.alphaBlend(gold.withValues(alpha: dark ? 0.12 : 0.08), base),
          ],
          stops: const <double>[0, 0.45, 1],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          CustomPaint(
            painter: _AdhanPainter(id: backgroundId, gold: gold, dark: dark),
          ),
          if (child != null) child!,
        ],
      ),
    );
  }
}

class _AdhanPainter extends CustomPainter {
  _AdhanPainter({required this.id, required this.gold, required this.dark});

  final String id;
  final Color gold;
  final bool dark;

  double get _ink => dark ? 0.42 : 0.34;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = gold.withValues(alpha: _ink);
    final Paint soft = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = gold.withValues(alpha: _ink * 0.55);

    switch (id) {
      case 'star':
        _stars(canvas, size, soft);
        _bandTop(canvas, size, line);
        _bandBottom(canvas, size, line);
        break;
      case 'arch':
        _bandTop(canvas, size, line);
        _arches(canvas, size, line);
        break;
      case 'dome':
        _bandTop(canvas, size, line);
        _skyline(canvas, size, line);
        break;
      default:
        _bandTop(canvas, size, line);
        _bandBottom(canvas, size, line);
    }
  }

  // ---------- عناصر مشتركة ----------

  /// شريط زخرفي رفيع في الأعلى: سلسلة أقواس صغيرة.
  void _bandTop(Canvas canvas, Size size, Paint paint) {
    final double y = size.height * 0.085;
    final double w = 34;
    final Path path = Path()..moveTo(0, y + w * 0.5);
    for (double x = 0; x < size.width + w; x += w) {
      path.quadraticBezierTo(x + w / 2, y - w * 0.35, x + w, y + w * 0.5);
    }
    canvas.drawPath(path, paint);
    canvas.drawLine(
      Offset(0, y + w * 0.72),
      Offset(size.width, y + w * 0.72),
      paint,
    );
  }

  /// شريط سفلي: معينات صغيرة على خط.
  void _bandBottom(Canvas canvas, Size size, Paint paint) {
    final double y = size.height * 0.90;
    canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    for (double x = 18; x < size.width; x += 44) {
      final Path diamond = Path()
        ..moveTo(x, y - 7)
        ..lineTo(x + 7, y)
        ..lineTo(x, y + 7)
        ..lineTo(x - 7, y)
        ..close();
      canvas.drawPath(diamond, paint);
    }
  }

  void _stars(Canvas canvas, Size size, Paint paint) {
    const double step = 92;
    for (double y = step * 0.9; y < size.height * 0.86; y += step) {
      for (double x = step / 2; x < size.width; x += step) {
        _star(canvas, Offset(x, y), 13, paint);
      }
    }
  }

  void _star(Canvas canvas, Offset center, double radius, Paint paint) {
    for (final double offset in <double>[0, math.pi / 8]) {
      final Path path = Path();
      for (int i = 0; i < 8; i++) {
        final double a = (math.pi / 4) * i - math.pi / 2 + offset;
        final Offset point = center + Offset(math.cos(a), math.sin(a)) * radius;
        if (i == 0) {
          path.moveTo(point.dx, point.dy);
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  /// أقواس كبيرة في الأسفل، بتدرّج ذهبي خفيف بدل خط واحد.
  void _arches(Canvas canvas, Size size, Paint paint) {
    final double w = size.width / 2.6;
    final Rect area = Rect.fromLTWH(0, size.height * 0.55, size.width, size.height * 0.45);
    final Paint fill = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, area.top),
        Offset(0, area.bottom),
        <Color>[
          gold.withValues(alpha: _ink * 0.05),
          gold.withValues(alpha: _ink * 0.22),
        ],
      );
    for (double x = -w; x < size.width + w; x += w) {
      final Path arch = Path()
        ..moveTo(x, size.height)
        ..lineTo(x, area.top + w * 0.35)
        ..quadraticBezierTo(x + w / 2, area.top - w * 0.45, x + w, area.top + w * 0.35)
        ..lineTo(x + w, size.height)
        ..close();
      canvas.drawPath(arch, fill);
      canvas.drawPath(arch, paint);
    }
  }

  /// مسجد بتدرّج وظل ناعم: القبة والمنارات فوق أرضية متدرّجة.
  void _skyline(Canvas canvas, Size size, Paint paint) {
    final double baseY = size.height * 0.84;
    final Paint floorFill = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, baseY),
        Offset(0, size.height),
        <Color>[
          gold.withValues(alpha: _ink * 0.22),
          gold.withValues(alpha: _ink * 0.06),
        ],
      );
    canvas.drawRect(Rect.fromLTWH(0, baseY, size.width, size.height - baseY), floorFill);
    canvas.drawLine(Offset(0, baseY), Offset(size.width, baseY), paint);

    final double cx = size.width / 2;
    final double domeR = size.width * 0.21;

    final Paint shadow = Paint()
      ..color = gold.withValues(alpha: _ink * 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    final Path dome = Path()
      ..moveTo(cx - domeR, baseY)
      ..quadraticBezierTo(cx - domeR * 0.95, baseY - domeR * 1.35, cx, baseY - domeR * 1.42)
      ..quadraticBezierTo(cx + domeR * 0.95, baseY - domeR * 1.35, cx + domeR, baseY);
    canvas.drawPath(dome, shadow);

    final Paint domeFill = Paint()
      ..shader = ui.Gradient.linear(
        Offset(cx, baseY - domeR * 1.42),
        Offset(cx, baseY),
        <Color>[
          gold.withValues(alpha: _ink * 0.30),
          gold.withValues(alpha: _ink * 0.08),
        ],
      );
    canvas.drawPath(dome, domeFill);
    canvas.drawPath(dome, paint);

    // هلال صغير فوق القبة.
    canvas.drawCircle(
      Offset(cx, baseY - domeR * 1.60),
      domeR * 0.10,
      paint,
    );

    for (final double dx in <double>[-domeR * 1.85, domeR * 1.85]) {
      final double mx = cx + dx;
      final double mw = size.width * 0.048;
      final double mh = domeR * 2.0;
      final Path minaret = Path()
        ..moveTo(mx - mw, baseY)
        ..lineTo(mx - mw, baseY - mh)
        ..lineTo(mx, baseY - mh - mw * 1.8)
        ..lineTo(mx + mw, baseY - mh)
        ..lineTo(mx + mw, baseY)
        ..close();
      canvas.drawPath(minaret, shadow);
      canvas.drawPath(minaret, domeFill);
      canvas.drawPath(minaret, paint);
    }
  }

  @override
  bool shouldRepaint(_AdhanPainter oldDelegate) =>
      oldDelegate.id != id || oldDelegate.gold != gold || oldDelegate.dark != dark;
}
