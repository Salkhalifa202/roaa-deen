import 'dart:math' as math;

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
            base,
            Color.alphaBlend(gold.withValues(alpha: dark ? 0.10 : 0.07), base),
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          CustomPaint(
            painter: _AdhanPainter(
              id: backgroundId,
              gold: gold,
              dark: dark,
            ),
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

  @override
  void paint(Canvas canvas, Size size) {
    final double ink = dark ? 0.16 : 0.12;
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = gold.withValues(alpha: ink);
    final Paint fill = Paint()..color = gold.withValues(alpha: ink * 0.7);

    switch (id) {
      case 'star':
        const double step = 74;
        for (double y = step / 2; y < size.height; y += step) {
          for (double x = step / 2; x < size.width; x += step) {
            _star(canvas, Offset(x, y), 15, stroke);
          }
        }
        break;
      case 'arch':
        final double w = size.width / 3.2;
        for (double x = -w; x < size.width + w; x += w) {
          _arch(canvas, x, size.height, w, stroke);
        }
        break;
      case 'dome':
        _skyline(canvas, size, stroke, fill);
        break;
      default:
        final Paint line = Paint()
          ..color = gold.withValues(alpha: ink * 1.6)
          ..strokeWidth = 1;
        canvas.drawLine(
          Offset(0, size.height * 0.16),
          Offset(size.width, size.height * 0.16),
          line,
        );
        canvas.drawLine(
          Offset(0, size.height * 0.84),
          Offset(size.width, size.height * 0.84),
          line,
        );
    }
  }

  void _star(Canvas canvas, Offset center, double radius, Paint paint) {
    final Path path = Path();
    for (int i = 0; i < 8; i++) {
      final double a = (math.pi / 4) * i - math.pi / 2;
      final Offset point = center + Offset(math.cos(a), math.sin(a)) * radius;
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    final Path inner = Path();
    for (int i = 0; i < 8; i++) {
      final double a = (math.pi / 4) * i - math.pi / 2 + math.pi / 8;
      final Offset point = center + Offset(math.cos(a), math.sin(a)) * radius;
      if (i == 0) {
        inner.moveTo(point.dx, point.dy);
      } else {
        inner.lineTo(point.dx, point.dy);
      }
    }
    inner.close();
    canvas.drawPath(path, paint);
    canvas.drawPath(inner, paint);
  }

  void _arch(Canvas canvas, double left, double bottom, double width, Paint paint) {
    final double height = width * 1.35;
    final Path path = Path()
      ..moveTo(left, bottom)
      ..lineTo(left, bottom - height * 0.55)
      ..quadraticBezierTo(
        left + width / 2,
        bottom - height * 1.25,
        left + width,
        bottom - height * 0.55,
      )
      ..lineTo(left + width, bottom);
    canvas.drawPath(path, paint);
  }

  void _skyline(Canvas canvas, Size size, Paint stroke, Paint fill) {
    final double baseY = size.height * 0.86;
    final Path body = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, baseY)
      ..lineTo(size.width, baseY)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(body, fill);

    final double cx = size.width / 2;
    final double domeR = size.width * 0.20;
    final Path dome = Path()
      ..moveTo(cx - domeR, baseY)
      ..quadraticBezierTo(cx - domeR * 0.9, baseY - domeR * 1.25, cx, baseY - domeR * 1.3)
      ..quadraticBezierTo(cx + domeR * 0.9, baseY - domeR * 1.25, cx + domeR, baseY);
    canvas.drawPath(dome, stroke);

    for (final double dx in <double>[-domeR * 1.75, domeR * 1.75]) {
      final double mx = cx + dx;
      final double mw = size.width * 0.045;
      final double mh = domeR * 1.9;
      final Path minaret = Path()
        ..moveTo(mx - mw, baseY)
        ..lineTo(mx - mw, baseY - mh)
        ..lineTo(mx, baseY - mh - mw * 1.6)
        ..lineTo(mx + mw, baseY - mh)
        ..lineTo(mx + mw, baseY)
        ..close();
      canvas.drawPath(minaret, stroke);
    }
  }

  @override
  bool shouldRepaint(_AdhanPainter oldDelegate) =>
      oldDelegate.id != id || oldDelegate.gold != gold || oldDelegate.dark != dark;
}
