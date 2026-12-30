import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// قرص البوصلة الذهبي: وردة بتلف مع اتجاه الموبايل، وعلامة الكعبة ثابتة
/// في مكانها الحقيقي، ومؤشر أعلى الشاشة بيبيّن الاتجاه اللي إنت واقف عليه.
///
/// لما الدقة تكون ضعيفة، القرص بيتعرض باهت ([muted]) — الإبرة ما بتدّعيش
/// ثقة مش موجودة.
class QiblaCompass extends StatelessWidget {
  const QiblaCompass({
    super.key,
    required this.trueHeading,
    required this.qiblaBearing,
    this.muted = false,
    this.facing = false,
  });

  /// اتجاه أعلى الشاشة من الشمال الحقيقي (درجات).
  final double trueHeading;

  /// اتجاه القبلة من الشمال الحقيقي (درجات).
  final double qiblaBearing;

  /// هل القراية الحالية مش موثوقة؟
  final bool muted;

  /// هل الموبايل في اتجاه القبلة؟
  final bool facing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AspectRatio(
      aspectRatio: 1,
      child: CustomPaint(
        painter: _QiblaDialPainter(
          trueHeading: trueHeading,
          qiblaBearing: qiblaBearing,
          muted: muted,
          facing: facing,
          gold: theme.colorScheme.secondary,
          goldBright: const Color(0xFFE0C158),
          ring: theme.colorScheme.onSurface.withValues(alpha: 0.18),
          label: theme.colorScheme.onSurface,
          textDirection: Directionality.of(context),
        ),
      ),
    );
  }
}

class _QiblaDialPainter extends CustomPainter {
  _QiblaDialPainter({
    required this.trueHeading,
    required this.qiblaBearing,
    required this.muted,
    required this.facing,
    required this.gold,
    required this.goldBright,
    required this.ring,
    required this.label,
    required this.textDirection,
  });

  final double trueHeading;
  final double qiblaBearing;
  final bool muted;
  final bool facing;
  final Color gold;
  final Color goldBright;
  final Color ring;
  final Color label;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = size.shortestSide / 2;
    final double dialRadius = radius * 0.94;
    final double alpha = muted ? 0.5 : 1.0;

    // خلفية القرص
    canvas.drawCircle(
      center,
      dialRadius,
      Paint()..color = gold.withValues(alpha: muted ? 0.03 : 0.06),
    );
    canvas.drawCircle(
      center,
      dialRadius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.012
        ..color = gold.withValues(alpha: 0.45 * alpha),
    );

    // وردة البوصلة بتلف عكس اتجاه الموبايل، فأعلى الشاشة دايمًا هو اللي
    // إنت واقف عليه، والشمال الحقيقي هو اللي بيتحرك.
    final double rotDegrees = -trueHeading;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotDegrees * math.pi / 180.0);

    // الشرطات
    for (int degree = 0; degree < 360; degree += 5) {
      final bool major = degree % 15 == 0;
      final bool cardinal = degree % 90 == 0;
      final double length = cardinal
          ? dialRadius * 0.075
          : major
              ? dialRadius * 0.045
              : dialRadius * 0.025;
      final double inner = dialRadius - length;
      final double angle = (degree - 90) * math.pi / 180.0;
      final Offset from = Offset(
        math.cos(angle) * inner,
        math.sin(angle) * inner,
      );
      final Offset to = Offset(
        math.cos(angle) * dialRadius,
        math.sin(angle) * dialRadius,
      );
      canvas.drawLine(
        from,
        to,
        Paint()
          ..strokeWidth = cardinal ? radius * 0.008 : radius * 0.004
          ..color = (cardinal ? gold : label)
              .withValues(alpha: (cardinal ? 0.85 : 0.30) * alpha),
      );
    }

    // علامة الكعبة على اتجاه القبلة في إطار القرص
    final double kaabaAngle = (qiblaBearing - 90) * math.pi / 180.0;
    final Offset kaaba = Offset(
      math.cos(kaabaAngle) * dialRadius * 0.88,
      math.sin(kaabaAngle) * dialRadius * 0.88,
    );
    canvas.drawLine(
      Offset.zero,
      kaaba,
      Paint()
        ..strokeWidth = radius * 0.010
        ..strokeCap = StrokeCap.round
        ..color = gold.withValues(alpha: 0.85 * alpha),
    );
    final Paint kaabaPaint = Paint()
      ..color = (facing ? const Color(0xFF7BD88F) : goldBright)
          .withValues(alpha: muted ? 0.8 : 1.0);
    final double half = radius * 0.055;
    final Path diamond = Path()
      ..moveTo(kaaba.dx, kaaba.dy - half)
      ..lineTo(kaaba.dx + half, kaaba.dy)
      ..lineTo(kaaba.dx, kaaba.dy + half)
      ..lineTo(kaaba.dx - half, kaaba.dy)
      ..close();
    canvas.drawPath(diamond, kaabaPaint);
    canvas.drawPath(
      diamond,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.008
        ..color = const Color(0xFF0B0B0C).withValues(alpha: 0.55),
    );

    canvas.restore();

    // الجهات الأربع: بتتحرك مع القرص بس بتتقري upright، مش متلفة.
    // كلمات كاملة مش حروف: «ش» كانت بتتقرا شمال وشرق في نفس الوقت،
    // والحرف الغلط على قرص قبلة معناه اتجاه غلط.
    const List<(double, String)> cardinals = <(double, String)>[
      (0, 'شمال'),
      (90, 'شرق'),
      (180, 'جنوب'),
      (270, 'غرب'),
    ];
    for (final (double degree, String text) in cardinals) {
      final double angle = (degree + rotDegrees - 90) * math.pi / 180.0;
      final double r = dialRadius * 0.70;
      _paintLabel(
        canvas,
        text,
        center + Offset(math.cos(angle) * r, math.sin(angle) * r),
        fontSize: radius * 0.075,
        color: (degree == 0 ? goldBright : label).withValues(alpha: alpha),
        bold: degree == 0,
      );
    }

    // مؤشر أعلى الشاشة: الاتجاه اللي الموبايل بيشاور عليه
    final Path pointer = Path()
      ..moveTo(center.dx, radius * 0.045)
      ..lineTo(center.dx - radius * 0.055, radius * 0.135)
      ..lineTo(center.dx + radius * 0.055, radius * 0.135)
      ..close();
    canvas.drawPath(
      pointer,
      Paint()..color = (facing ? const Color(0xFF7BD88F) : goldBright)
          .withValues(alpha: muted ? 0.6 : 1),
    );

    // نقطة المركز
    canvas.drawCircle(
      center,
      radius * 0.022,
      Paint()..color = gold.withValues(alpha: 0.9 * alpha),
    );
  }

  void _paintLabel(
    Canvas canvas,
    String text,
    Offset position, {
    required double fontSize,
    required Color color,
    bool bold = false,
  }) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          color: color,
        ),
      ),
      textDirection: textDirection,
      textAlign: TextAlign.center,
    )..layout();
    painter.paint(
      canvas,
      position - Offset(painter.width / 2, painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _QiblaDialPainter old) =>
      old.trueHeading != trueHeading ||
      old.qiblaBearing != qiblaBearing ||
      old.muted != muted ||
      old.facing != facing;
}
