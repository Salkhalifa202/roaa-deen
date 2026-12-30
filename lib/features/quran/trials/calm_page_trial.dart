// عيّنة تجربة: صفحة المصحف بالبرواز الهندسي الملكي والخرطوشة.
//
// الملف ده مستقل تمامًا: مابيستوردش أي حاجة من شاشة المصحف القائمة، ومابيعدّلش
// أي ملف برّا المجلد ده. الغرض إن المستخدم يشوف الشكل قبل ما نثبّت أي قرار.
//
// اللي بيترسم هنا:
//   ١. برواز هندسي مزدوج ملاصق لحواف الشاشة، زمردي مطعّم بذهب، ويسيب مساحة
//      واسعة للنص.
//   ٢. تاج في أعلى البرواز: الجزء والحزب يمين، واسم السورة شمال.
//   ٣. خرطوشة السورة: مستطيل زمردي بحدود ذهبية، وردتين هندسيتين على الجانبين،
//      واسم السورة بخط QUL للجذب (اللي هو أقرب شكل متاح للثلث) في المنتصف.
//   ٤. شريط سفلي ثابت: اسم السورة يمين، رقم الصفحة المزخرف في النص، والجزء
//      والحزب والربع شمال — ومعاه دليل ألوان التجويد في صفين.
//   ٥. شرايط تفاعلية تظهر عند اللمس: شريط أدوات فوق وشريط مشغّل تحت.
//
// ملاحظة على الخط: مفيش خط ثلث في التطبيق. اسم السورة هنا بيتكتب بخط
// SurahName (assets/fonts/SurahName-Regular.ttf) من QUL: شكل واحد لكل سورة
// على U+E000 + رقم السورة، و«سُورَةُ» داخلة في الشكل نفسه. أقرب حاجة
// للثلث المزخرف المتاحة، وبيتعرض في التقرير إن ده اللي اتعمل.
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// ألوان الهوية — نفس باليتة التطبيق (زمردي ملكي + ذهبي هادي).
abstract final class TrialPalette {
  static const Color emerald = Color(0xFF0B3A31);
  static const Color emeraldDeep = Color(0xFF072A24);
  static const Color emeraldLight = Color(0xFF14564A);
  static const Color gold = Color(0xFFB08D3F);
  static const Color goldBright = Color(0xFFD8BC77);
  static const Color goldDim = Color(0xFF8A6C2E);
  static const Color paper = Color(0xFFFBF7EC);
  static const Color ink = Color(0xFF1B1A17);
  static const Color muted = Color(0xFF6F6A5C);
  static const Color barInk = Color(0xFFF2EAD6);
  static const Color amoled = Color(0xFF000000);
  static const Color amoledInk = Color(0xFFEDE7D7);
}

/// وضع الصفحة: نهاري على ورق كريمي، أو ليلي AMOLED أسود بالكامل.
enum TrialTone { day, night }

/// بيانات الصفحة اللي بتتعرض في التاج والشريط.
class TrialPageInfo {
  const TrialPageInfo({
    required this.page,
    required this.juzLabel,
    required this.juz,
    required this.hizb,
    required this.rub,
    required this.surahLabel,
    required this.surahGlyph,
  });

  final int page;
  final String juzLabel;
  final int juz;
  final int hizb;
  final int rub;
  final String surahLabel;

  /// الحرف الواحد اللي بيرسم اسم السورة: U+E000 + رقم السورة.
  final String surahGlyph;

  /// صفحة ٣٥٠ — سورة النور، الجزء ١٨، الحزب ٣٥، الربع ٤.
  static const TrialPageInfo page350 = TrialPageInfo(
    page: 350,
    juzLabel: 'الثامن عشر',
    juz: 18,
    hizb: 35,
    rub: 4,
    surahLabel: 'سورة النور',
    surahGlyph: '\uE018',
  );
}

/// قواعد التجويد وألوانها في الوضع الليلي — نفس ألوان `tajweed.dart`
/// مرفوعة درجة عشان تبان على أسود AMOLED.
const List<(String, String, Color)> kTrialTajweedLegend = <(String, String, Color)>[
  ('ghunnah', 'غُنّة', Color(0xFFF0B64A)),
  ('idgham_ghunnah', 'إدغام بغُنّة', Color(0xFF63D07C)),
  ('idgham_wo_ghunnah', 'إدغام بغير غُنّة', Color(0xFF35C3B2)),
  ('idgham_shafawi', 'إدغام شفوي', Color(0xFF4AD8C8)),
  ('idgham_mutajanisayn', 'إدغام متجانسين', Color(0xFFBE9E8C)),
  ('idgham_mutaqaribayn', 'إدغام متقاربين', Color(0xFFCBAD9F)),
  ('ikhafa', 'إخفاء', Color(0xFFF08A3C)),
  ('ikhafa_shafawi', 'إخفاء شفوي', Color(0xFFF58C8C)),
  ('iqlab', 'إقلاب', Color(0xFFCE7BE8)),
  ('qalaqah', 'قلقلة', Color(0xFF56AEF7)),
  ('madda_normal', 'مدّ طبيعي', Color(0xFFE2C46B)),
  ('madda_permissible', 'مدّ جائز منفصل', Color(0xFFE6BA50)),
  ('madda_obligatory', 'مدّ واجب متصل', Color(0xFFDBA83B)),
  ('madda_necessary', 'مدّ لازم', Color(0xFFE86A6A)),
];

/// الصفحة كاملة: البرواز + التاج + الخرطوشة + النص + الشريط السفلي.
///
/// [page] هو الصفحة نفسها (صورة أو نص) وبيتمركز جوه البرواز. العيّنة
/// مابتفترضش إن الصفحة صورة ولا نص، عشان تشتغل مع الاتنين.
class CalmPageTrial extends StatelessWidget {
  const CalmPageTrial({
    super.key,
    required this.page,
    this.info = TrialPageInfo.page350,
    this.tone = TrialTone.day,
    this.framed = true,
    this.tajweed = false,
    this.legend = false,
    this.showControls = false,
  });

  final Widget page;
  final TrialPageInfo info;
  final TrialTone tone;
  final bool framed;
  final bool tajweed;
  final bool legend;
  final bool showControls;

  bool get _night => tone == TrialTone.night;

  @override
  Widget build(BuildContext context) {
    final Color paper = _night ? TrialPalette.amoled : TrialPalette.paper;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: ColoredBox(
        color: paper,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (framed)
              Positioned.fill(
                bottom: 200,
                child: CustomPaint(
                  painter: _FramePainter(night: _night),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(48, 116, 48, 52),
                    child: page,
                  ),
                ),
              )
            else
              Positioned.fill(
                bottom: 200,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(74, 150, 74, 56),
                  child: page,
                ),
              ),
            if (framed)
              Positioned(
                top: 2,
                left: 0,
                right: 0,
                child: Center(child: _Crown(info: info, night: _night)),
              )
            else
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 150,
                child: _ThinTopBar(info: info, night: _night),
              ),
            if (legend)
              Positioned(
                left: 60,
                right: 60,
                bottom: 172,
                child: _TajweedLegend(night: _night),
              ),
            Positioned(
              left: 40,
              right: 40,
              bottom: 30,
              child: _InfoBar(info: info, night: _night),
            ),
            if (showControls) ...<Widget>[
              Positioned(
                top: 14,
                left: 24,
                right: 24,
                child: _TrialToolbar(night: _night, tajweed: tajweed),
              ),
              Positioned(
                bottom: 24,
                left: 24,
                right: 24,
                child: _PlayerBar(night: _night),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- البرواز
/// برواز هندسي مزدوج: شريط زمردي، وشريط زخرفة (نجمة ثمانية متكررة)،
/// وخطين ذهبيين، وعقدة هندسية في كل ركن.
class _FramePainter extends CustomPainter {
  const _FramePainter({required this.night});

  final bool night;

  static const double _edge = 42; // سُمك البرواز
  static const double _band = 26; // سُمك شريط الزخرفة
  static const double _inset = 7;

  @override
  void paint(Canvas canvas, Size size) {
    final Color em = night ? TrialPalette.emeraldDeep : TrialPalette.emerald;
    final Color em2 = night ? TrialPalette.emerald : TrialPalette.emeraldLight;
    final Paint fill = Paint()..color = em;

    // الشريط الزمردي على الحواف الأربعة.
    final Rect outer = Offset.zero & size;
    final Rect inner = Rect.fromLTWH(
      _edge,
      _edge,
      size.width - _edge * 2,
      size.height - _edge * 2,
    );
    final Path ring = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(outer)
      ..addRect(inner);
    canvas.drawPath(
      ring,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[em2, em, em2],
        ).createShader(outer),
    );

    // الزخرفة: نجمة ثمانية كل ٤٠ بكسل، موصولة بخط.
    final Paint gold = Paint()
      ..color = TrialPalette.gold.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    void strap(Rect band, bool horizontal) {
      canvas.save();
      canvas.clipRect(band);
      final double length = horizontal ? band.width : band.height;
      final double mid = horizontal ? band.center.dy : band.center.dx;
      for (double t = 0; t < length; t += 40) {
        final Offset c = horizontal
            ? Offset(band.left + t + 20, mid)
            : Offset(mid, band.top + t + 20);
        canvas.drawLine(
          horizontal
              ? Offset(band.left + t, mid)
              : Offset(mid, band.top + t),
          horizontal
              ? Offset(band.left + t + 40, mid)
              : Offset(mid, band.top + t + 40),
          gold,
        );
        canvas.save();
        canvas.translate(c.dx, c.dy);
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: 16, height: 16),
          gold,
        );
        canvas.rotate(math.pi / 4);
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: 16, height: 16),
          gold,
        );
        canvas.restore();
      }
      canvas.restore();
    }

    strap(Rect.fromLTWH(0, _inset, size.width, _band), true);
    strap(Rect.fromLTWH(0, size.height - _inset - _band, size.width, _band), true);
    strap(Rect.fromLTWH(_inset, 0, _band, size.height), false);
    strap(Rect.fromLTWH(size.width - _inset - _band, 0, _band, size.height), false);

    // خطوط ذهبية: إطار مزدوج.
    final Paint hair = Paint()
      ..color = TrialPalette.gold.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawRect(outer.deflate(_inset), hair);
    canvas.drawRect(outer.deflate(_inset + _band), hair);
    canvas.drawRect(
      outer.deflate(_edge),
      hair..color = TrialPalette.gold.withValues(alpha: 0.5),
    );

    // عقدة في كل ركن.
    for (final Offset c in <Offset>[
      Offset(_edge, _edge),
      Offset(size.width - _edge, _edge),
      Offset(_edge, size.height - _edge),
      Offset(size.width - _edge, size.height - _edge),
    ]) {
      _paintRosette(canvas, c, 31, em, night: night);
    }
  }

  @override
  bool shouldRepaint(_FramePainter oldDelegate) => oldDelegate.night != night;
}

/// وردة هندسية: نجمة ثمانية + ثمانية أقراص + قلب زمردي.
void _paintRosette(
  Canvas canvas,
  Offset centre,
  double r,
  Color core, {
  required bool night,
  double opacity = 1,
}) {
  final Paint gold = Paint()
    ..color = TrialPalette.gold.withValues(alpha: opacity)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6;
  canvas.drawCircle(centre, r, gold);
  canvas.drawCircle(
    centre,
    r * 0.87,
    Paint()
      ..color = TrialPalette.gold.withValues(alpha: opacity * 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7,
  );
  for (final double rot in <double>[0, math.pi / 4]) {
    canvas.save();
    canvas.translate(centre.dx, centre.dy);
    canvas.rotate(rot);
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: r * 1.17, height: r * 1.17),
      gold,
    );
    canvas.restore();
  }
  final Paint dot = Paint()..color = TrialPalette.gold.withValues(alpha: opacity * 0.9);
  for (int k = 0; k < 8; k++) {
    final double a = 2 * math.pi * k / 8 - math.pi / 2;
    canvas.drawCircle(
      centre + Offset(math.cos(a), math.sin(a)) * (r * 0.735),
      r * 0.10,
      dot,
    );
  }
  canvas.drawCircle(centre, r * 0.29, Paint()..color = core);
  canvas.drawCircle(
    centre,
    r * 0.29,
    Paint()
      ..color = TrialPalette.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1,
  );
}

// ---------------------------------------------------------------- التاج
class _Crown extends StatelessWidget {
  const _Crown({required this.info, required this.night});

  final TrialPageInfo info;
  final bool night;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 880,
      height: 96,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: CustomPaint(
              painter: _OctagonPainter(
                fill: night ? TrialPalette.emeraldDeep : TrialPalette.emeraldLight,
                border: TrialPalette.gold,
                cut: 22,
                insetTop: 10,
              ),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 104, top: 20),
              child: Text(
                info.surahLabel,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 23,
                  color: TrialPalette.barInk,
                ),
              ),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 104, top: 20),
              child: Text(
                'الجزء ${info.juzLabel} · الحزب ${_ar(info.hizb)}',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 23,
                  color: TrialPalette.barInk,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThinTopBar extends StatelessWidget {
  const _ThinTopBar({required this.info, required this.night});

  final TrialPageInfo info;
  final bool night;

  @override
  Widget build(BuildContext context) {
    final Color c = night ? TrialPalette.muted : TrialPalette.muted;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 84),
      child: Row(
        children: <Widget>[
          Text(
            'الجزء ${info.juzLabel} · الحزب ${_ar(info.hizb)}',
            style: TextStyle(fontFamily: 'Cairo', fontSize: 29, color: c),
          ),
          const Spacer(),
          Text(
            info.surahLabel,
            style: TextStyle(fontFamily: 'Cairo', fontSize: 29, color: c),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- الخرطوشة
/// خرطوشة السورة: مستطيل ثماني الأركان، زمردي بحدود ذهبية، وردتين على
/// الجانبين، واسم السورة في النص بخط QUL للجذب.
class SurahCartouche extends StatelessWidget {
  const SurahCartouche({
    super.key,
    required this.glyph,
    this.width = 800,
    this.height = 190,
    this.night = false,
  });

  final String glyph;
  final double width;
  final double height;
  final bool night;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned.fill(
            child: CustomPaint(
              painter: _CartouchePainter(night: night),
            ),
          ),
          Text(
            glyph,
            style: TextStyle(
              fontFamily: 'SurahName',
              fontSize: 126,
              color: TrialPalette.goldBright,
            ),
          ),
        ],
      ),
    );
  }
}

class _CartouchePainter extends CustomPainter {
  const _CartouchePainter({required this.night});

  final bool night;

  @override
  void paint(Canvas canvas, Size size) {
    const double cut = 26;
    final Path oct = Path()
      ..moveTo(cut, 0)
      ..lineTo(size.width - cut, 0)
      ..lineTo(size.width, cut)
      ..lineTo(size.width, size.height - cut)
      ..lineTo(size.width - cut, size.height)
      ..lineTo(cut, size.height)
      ..lineTo(0, size.height - cut)
      ..lineTo(0, cut)
      ..close();

    final Rect box = Offset.zero & size;
    canvas.drawPath(
      oct,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: night
              ? <Color>[TrialPalette.emeraldLight, TrialPalette.emeraldDeep, TrialPalette.emeraldLight]
              : <Color>[TrialPalette.emeraldLight, TrialPalette.emerald, TrialPalette.emeraldLight],
        ).createShader(box),
    );
    canvas.drawPath(
      oct,
      Paint()
        ..color = TrialPalette.gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // خط ذهبي داخلي مزدوج.
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(
      (size.width - 24) / size.width,
      (size.height - 24) / size.height,
    );
    canvas.translate(-size.width / 2, -size.height / 2);
    canvas.drawPath(
      oct,
      Paint()
        ..color = TrialPalette.gold.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
    canvas.restore();

    _paintRosette(
      canvas,
      Offset(size.height * 0.46, size.height / 2),
      size.height * 0.36,
      night ? TrialPalette.emeraldDeep : TrialPalette.emerald,
      night: night,
    );
    _paintRosette(
      canvas,
      Offset(size.width - size.height * 0.46, size.height / 2),
      size.height * 0.36,
      night ? TrialPalette.emeraldDeep : TrialPalette.emerald,
      night: night,
    );
  }

  @override
  bool shouldRepaint(_CartouchePainter oldDelegate) => oldDelegate.night != night;
}

class _OctagonPainter extends CustomPainter {
  const _OctagonPainter({
    required this.fill,
    required this.border,
    required this.cut,
    this.insetTop = 0,
  });

  final Color fill;
  final Color border;
  final double cut;
  final double insetTop;

  @override
  void paint(Canvas canvas, Size size) {
    final double h = size.height - insetTop;
    final Path p = Path()
      ..moveTo(cut, 0)
      ..lineTo(size.width - cut, 0)
      ..lineTo(size.width, cut)
      ..lineTo(size.width, h - cut)
      ..lineTo(size.width - cut, h)
      ..lineTo(cut, h)
      ..lineTo(0, h - cut)
      ..lineTo(0, cut)
      ..close();
    canvas.save();
    canvas.translate(0, insetTop);
    canvas.drawPath(p, Paint()..color = fill);
    canvas.drawPath(
      p,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OctagonPainter oldDelegate) => true;
}

// ---------------------------------------------------------------- الشريط السفلي
class _InfoBar extends StatelessWidget {
  const _InfoBar({required this.info, required this.night});

  final TrialPageInfo info;
  final bool night;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 132,
      padding: const EdgeInsets.symmetric(horizontal: 26),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            night ? TrialPalette.emeraldLight : TrialPalette.emeraldLight,
            night ? TrialPalette.emeraldDeep : TrialPalette.emerald,
            TrialPalette.emeraldDeep,
          ],
        ),
        border: Border.all(color: TrialPalette.gold, width: 1.3),
      ),
      child: Row(
        children: <Widget>[
          Text(
            info.surahLabel,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 27,
              color: TrialPalette.barInk,
            ),
          ),
          const Spacer(),
          PageMedallion(page: info.page),
          const Spacer(),
          Text(
            'الجزء ${_ar(info.juz)} · الحزب ${_ar(info.hizb)} · الربع ${_ar(info.rub)}',
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 22,
              color: TrialPalette.barInk,
            ),
          ),
        ],
      ),
    );
  }
}

/// رقم الصفحة جوه وردة هندسية.
class PageMedallion extends StatelessWidget {
  const PageMedallion({super.key, required this.page, this.size = 74});

  final int page;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned.fill(
            child: CustomPaint(painter: _MedallionPainter(size: size)),
          ),
          Text(
            _ar(page),
            style: TextStyle(
              fontFamily: 'AmiriQuran',
              fontSize: size * 0.42,
              color: TrialPalette.goldBright,
            ),
          ),
        ],
      ),
    );
  }
}

class _MedallionPainter extends CustomPainter {
  const _MedallionPainter({required this.size});

  final double size;

  @override
  void paint(Canvas canvas, Size s) {
    _paintRosette(
      canvas,
      s.center(Offset.zero),
      s.width / 2 - 2,
      TrialPalette.emeraldDeep,
      night: false,
      opacity: 0.95,
    );
  }

  @override
  bool shouldRepaint(_MedallionPainter oldDelegate) => oldDelegate.size != size;
}

// ---------------------------------------------------------------- التجويد
class _TajweedLegend extends StatelessWidget {
  const _TajweedLegend({required this.night});

  final bool night;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: night
            ? TrialPalette.emeraldDeep.withValues(alpha: 0.55)
            : TrialPalette.emerald.withValues(alpha: 0.055),
        border: Border.all(color: TrialPalette.gold.withValues(alpha: 0.3)),
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 20,
        runSpacing: 11,
        children: <Widget>[
          for (final (String _, String label, Color color) in kTrialTajweedLegend)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 7),
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 20,
                    color: night ? TrialPalette.amoledInk : TrialPalette.muted,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- الشرايط التفاعلية
class _TrialToolbar extends StatelessWidget {
  const _TrialToolbar({required this.night, required this.tajweed});

  final bool night;
  final bool tajweed;

  @override
  Widget build(BuildContext context) {
    const List<(IconData, String)> items = <(IconData, String)>[
      (Icons.menu_rounded, 'القائمة'),
      (Icons.brightness_6_rounded, 'الوضع والخلفيات'),
      (Icons.palette_outlined, 'التجويد'),
      (Icons.blur_on_rounded, 'الفواصل'),
    ];
    return Container(
      height: 104,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: TrialPalette.emeraldDeep.withValues(alpha: 0.97),
        border: Border.all(color: TrialPalette.gold, width: 1.2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: <Widget>[
          for (final (IconData icon, String label) in items)
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(icon, size: 28, color: TrialPalette.barInk),
                const SizedBox(height: 5),
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 18,
                    color: TrialPalette.barInk,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _PlayerBar extends StatelessWidget {
  const _PlayerBar({required this.night});

  final bool night;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 172,
      padding: const EdgeInsets.symmetric(horizontal: 26),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: TrialPalette.emeraldDeep.withValues(alpha: 0.98),
        border: Border.all(color: TrialPalette.gold, width: 1.2),
      ),
      child: Column(
        children: <Widget>[
          const SizedBox(height: 14),
          // شريط التقدّم.
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: 0.32,
              minHeight: 2,
              backgroundColor: TrialPalette.barInk.withValues(alpha: 0.18),
              valueColor: const AlwaysStoppedAnimation<Color>(TrialPalette.gold),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Container(
                width: 66,
                height: 66,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: TrialPalette.gold, width: 1.4),
                ),
                child: const Icon(
                  Icons.pause_rounded,
                  size: 30,
                  color: TrialPalette.barInk,
                ),
              ),
              const SizedBox(width: 20),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'مشاري العفاسي',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 26,
                      color: TrialPalette.barInk,
                    ),
                  ),
                  Text(
                    'سورة النور · الآية ٣',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 19,
                      color: TrialPalette.barInk,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              const Icon(Icons.repeat_rounded, size: 28, color: TrialPalette.barInk),
              const SizedBox(width: 26),
              const Icon(Icons.search_rounded, size: 28, color: TrialPalette.barInk),
            ],
          ),
        ],
      ),
    );
  }
}

/// أرقام عربية-هندية.
String _ar(int n) => '$n'.replaceAllMapped(
      RegExp('[0-9]'),
      (Match m) => const <String>[
        '٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩',
      ][int.parse(m.group(0)!)],
    );
