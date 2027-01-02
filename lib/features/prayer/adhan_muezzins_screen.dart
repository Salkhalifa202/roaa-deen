import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

import '../../core/notifications.dart';
import '../../core/settings_controller.dart';
import '../../core/strings.dart';
import '../../theme/royal_ornament.dart';
import 'adhan_library.dart';
import 'adhan_muezzins.dart';
import 'adhan_sounds.dart';

/// رقم عربي لعدد صغير. مستقل هنا عشان الشاشة متعتمدش على شاشة تانية.
String arabicCountLocal(int value) {
  const List<String> digits = <String>[
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];
  final StringBuffer out = StringBuffer();
  for (final String ch in '$value'.split('')) {
    final int at = '0123456789'.indexOf(ch);
    out.write(at >= 0 ? digits[at] : ch);
  }
  return out.toString();
}

/// «أصوات الأذان»: قايمة المؤذنين اللي طلبها صاحب التطبيق — كل واحد بعلم
/// بلده، وزرار تشغيل للاستماع، وعلامة ✓ على المختار.
///
/// اللي مفيش تسجيله عندنا بيبان بحالته الحقيقية («التسجيل مش متاح») ومش
/// بيقبل الاختيار، بدل ما نحط صوت مؤذن تاني مكانه.
class AdhanMuezzinsScreen extends StatefulWidget {
  const AdhanMuezzinsScreen({super.key});

  @override
  State<AdhanMuezzinsScreen> createState() => _AdhanMuezzinsScreenState();
}

class _AdhanMuezzinsScreenState extends State<AdhanMuezzinsScreen> {
  /// معرّف التسجيل اللي بيتشغّل دلوقتي (مش معرّف المؤذن).
  String? _playing;

  /// تسجيل بيتنزّل دلوقتي.
  String? _downloading;

  @override
  void dispose() {
    NotificationBridge.stopSound();
    super.dispose();
  }

  Future<void> _preview(AdhanSound sound) async {
    if (_playing == sound.id) {
      await NotificationBridge.stopSound();
      if (mounted) setState(() => _playing = null);
      return;
    }
    String asset = sound.asset;
    if (sound.remote) {
      asset = await AdhanLibrary.instance.localPath(sound) ?? '';
      if (asset.isEmpty) {
        // مش متنزّل: ننزّله مرة واحدة وبعدها نسمّعه.
        setState(() => _downloading = sound.id);
        await AdhanLibrary.instance.download(sound);
        asset = await AdhanLibrary.instance.localPath(sound) ?? '';
        if (mounted) setState(() => _downloading = null);
      }
    }
    if (asset.isEmpty) return;
    await NotificationBridge.previewSound(asset);
    if (mounted) setState(() => _playing = sound.id);
  }

  /// المؤذن المختار دلوقتي، وإلا أول واحد عنده تسجيل.
  AdhanMuezzin? _current(SettingsController settings) {
    for (final AdhanMuezzin m in adhanMuezzins) {
      if (m.soundId != null && m.soundId == settings.adhanSoundId) return m;
    }
    for (final AdhanMuezzin m in adhanMuezzins) {
      if (m.hasRecording) return m;
    }
    return null;
  }

  Future<void> _select(AdhanMuezzin muezzin) async {
    if (muezzin.soundId == null) return;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    await SettingsController.instance.setAdhanSoundId(muezzin.soundId!);
    messenger.showSnackBar(
      SnackBar(content: Text('${S.adhanMuezzinSelected} ${muezzin.label}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SettingsController settings = SettingsController.instance;

    return RoyalSectionScaffold(
      title: S.adhanMuezzinsTitle,
      child: AnimatedBuilder(
        animation: settings,
        builder: (BuildContext context, Widget? _) {
          final AdhanMuezzin? current = _current(settings);
          return ListView(
            padding: EdgeInsets.zero,
            children: <Widget>[
              _Hero(
                current: current,
                playing: current?.soundId != null && _playing == current!.soundId,
                downloading:
                    current?.soundId != null && _downloading == current!.soundId,
                onPlay: current?.soundId == null
                    ? null
                    : () => _preview(adhanSoundById(current!.soundId!)),
                onSet: current == null ? null : () => _select(current),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
                child: _SectionHeading(title: S.adhanAllMuezzins),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 156,
                  ),
                  itemCount: adhanMuezzins.length,
                  itemBuilder: (BuildContext context, int index) {
                    final AdhanMuezzin m = adhanMuezzins[index];
                    return _MuezzinTile(
                      muezzin: m,
                      selected: m.soundId != null && settings.adhanSoundId == m.soundId,
                      playing: m.soundId != null && _playing == m.soundId,
                      onTap: () => _select(m),
                      onPlay: m.soundId == null
                          ? null
                          : () => _preview(adhanSoundById(m.soundId!)),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// هيرو الصفحة: مؤذن مختار، زرار تشغيل، وإطار ذهبي مزدوج فوق أفق مسجد.
class _Hero extends StatelessWidget {
  const _Hero({
    required this.current,
    required this.playing,
    required this.downloading,
    required this.onPlay,
    required this.onSet,
  });

  final AdhanMuezzin? current;
  final bool playing;
  final bool downloading;
  final Future<void> Function()? onPlay;
  final VoidCallback? onSet;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    const Color ivory = Color(0xFFF3E7CE);
    const Color gold = Color(0xFFC9A227);
    return SizedBox(
      height: math.min(306, MediaQuery.sizeOf(context).height * 0.55),
      child: Stack(
        children: <Widget>[
          // خلفية زمردية + نقش أرابيسك خفيف + أفق المسجد ووهج ذهبي وراه.
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[Color(0xFF0B3B2E), Color(0xFF07251C)],
                ),
              ),
              child: CustomPaint(painter: _HeroBackdropPainter()),
            ),
          ),
          // إطار ذهبي مزدوج بحواف مزدانة، بنفس لغة إطار المصحف.
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: CustomPaint(
                painter: _DoubleFramePainter(color: gold.withValues(alpha: 0.62)),
              ),
            ),
          ),
          // خط ذهبي رفيع على اللحام مع الصفحة.
          PositionedDirectional(
            start: 0,
            end: 0,
            bottom: 0,
            child: Container(height: 1, color: gold.withValues(alpha: 0.6)),
          ),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    S.adhanCurrentMuezzin,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: gold,
                      letterSpacing: 1.6,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    current?.label ?? '—',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: ivory,
                      fontWeight: FontWeight.w700,
                      fontSize: 28,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    current?.country ?? '',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: gold.withValues(alpha: 0.92),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 14),
                  // زرار تشغيل ٦٤dp بحلقة ذهبية وحشوة زمردية.
                  GestureDetector(
                    onTap: onPlay == null ? null : () => onPlay!(),
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF0E4635),
                        border: Border.all(color: gold, width: 2),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.28),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: downloading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: gold,
                                ),
                              )
                            : Icon(
                                playing
                                    ? Icons.stop_rounded
                                    : Icons.play_arrow_rounded,
                                size: 34,
                                color: ivory,
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // حبّة «تعيين كمؤذن» بإطار ذهبي.
                  GestureDetector(
                    onTap: onSet,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: gold, width: 1.2),
                      ),
                      child: Text(
                        S.adhanSetAsMuezzin,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: ivory,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// عنوان قسم: نص + خط ذهبي رفيع + معيّن صغير.
class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color gold = RoyalPalette.goldFor(context);
    return Row(
      children: <Widget>[
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: RoyalPalette.teal,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            height: 0.9,
            color: gold.withValues(alpha: 0.45),
          ),
        ),
        const SizedBox(width: 8),
        Transform.rotate(
          angle: 0.7854,
          child: Container(width: 6, height: 6, color: gold),
        ),
      ],
    );
  }
}

/// بلاطة مؤذن في الشبكة: ميدالية بالعلم داخل حلقة ذهبية، والاسم والبلد.
class _MuezzinTile extends StatelessWidget {
  const _MuezzinTile({
    required this.muezzin,
    required this.selected,
    required this.playing,
    required this.onTap,
    required this.onPlay,
  });

  final AdhanMuezzin muezzin;
  final bool selected;
  final bool playing;
  final VoidCallback onTap;
  final Future<void> Function()? onPlay;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    const Color gold = Color(0xFFC9A227);
    final bool locked = !muezzin.hasRecording;
    return Material(
      color: selected ? const Color(0xFFF7EBCB) : const Color(0xFFF8F2E4),
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: locked ? null : onTap,
        onLongPress: onPlay == null ? null : () => onPlay!(),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? gold
                  : const Color(0xFFD9C08A).withValues(alpha: 0.85),
              width: selected ? 1.8 : 1,
            ),
          ),
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
          // المحتوى متوسّط رأسيًا: البلاطة المفتوحة (بدون حبّة) والمقفولة
          // (بحبّة) بيبانوا مليانين بنفس القدر.
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(color: gold, width: 2),
                    ),
                    clipBehavior: Clip.antiAlias,
                    // العلم المقفول بيفضل بلونه الحقيقي (٥٥٪ شفافية بس) —
                    // مش بيبهت لأخضر باهت، والحلقة الذهبية فاضلة مشبعة.
                    child: muezzin.flagCode == null
                        ? Icon(
                            Icons.mosque_rounded,
                            size: 26,
                            color: gold.withValues(alpha: 0.8),
                          )
                        : Opacity(
                            opacity: locked ? 0.55 : 1,
                            child: Image.asset(
                              'assets/flags/${muezzin.flagCode}.png',
                              fit: BoxFit.cover,
                              errorBuilder: (BuildContext context, Object _,
                                      StackTrace? _) =>
                                  Icon(
                                Icons.mosque_rounded,
                                size: 26,
                                color: gold.withValues(alpha: 0.8),
                              ),
                            ),
                          ),
                  ),
                  if (playing)
                    const Positioned.fill(
                      child: Center(
                        child: Icon(
                          Icons.volume_up_rounded,
                          size: 26,
                          color: Color(0xFF0B3B2E),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                muezzin.label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                  color: locked
                      ? const Color(0xFF6B6459)
                      : const Color(0xFF23302A),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                muezzin.country ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  color: const Color(0xFF8A8577),
                ),
              ),
              if (locked) ...<Widget>[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFBF6E7),
                    border: Border.all(color: const Color(0xFFD9C08A)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    S.adhanMuezzinSoon,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      color: const Color(0xFF8A6A16),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// خلفية الهيرو: نقش أرابيسك خفيف + أفق مسجد بوهج ذهبي وراه.
class _HeroBackdropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // نقش متكرّر (معينات وأقواس) بشفافية منخفضة جدًا.
    final Paint pattern = Paint()
      ..color = const Color(0xFFF3E7CE).withValues(alpha: 0.055)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const double step = 34;
    for (double y = 0; y < size.height; y += step) {
      for (double x = 0; x < size.width; x += step) {
        final Offset c = Offset(x, y);
        final Path diamond = Path()
          ..moveTo(c.dx, c.dy - step / 2)
          ..lineTo(c.dx + step / 2, c.dy)
          ..lineTo(c.dx, c.dy + step / 2)
          ..lineTo(c.dx - step / 2, c.dy)
          ..close();
        canvas.drawPath(diamond, pattern);
        canvas.drawCircle(c, step / 5, pattern);
      }
    }

    // وهج ذهبي خلف الأفق، متساوي ومش بقعي.
    final double horizon = size.height - 44;
    // وهج ناعم بثلاث درجات على ارتفاع كبير: مايبانش كشريط أو بقعة.
    final Rect glowRect = Rect.fromLTWH(0, horizon - 190, size.width, 260);
    canvas.drawRect(
      glowRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0x00C9A227),
            Color(0x24C9A227),
            Color(0x00C9A227),
          ],
          stops: <double>[0.0, 0.72, 1.0],
        ).createShader(glowRect),
    );

    // أفق المسجد: قباب ومآذن كمسارات متجهة.
    final Paint sky = Paint()..color = const Color(0xFF041A13);
    final Path p = Path()..moveTo(0, size.height);
    final double base = size.height - 12;
    p.lineTo(0, base);
    double x = 0;
    // مآذن وقباب بالتناوب.
    const List<double> widths = <double>[54, 74, 46, 96, 46, 74, 54];
    int i = 0;
    while (x < size.width) {
      final double w = widths[i % widths.length];
      if (i.isEven) {
        // مأذنة: جسم رفيع وقمة مدببة.
        final double cx = x + w / 2;
        p.lineTo(cx - 6, base);
        p.lineTo(cx - 6, base - 46);
        p.lineTo(cx, base - 62);
        p.lineTo(cx + 6, base - 46);
        p.lineTo(cx + 6, base);
      } else {
        // قبة: نصف دائرية على جسم قصير.
        p.lineTo(x + 6, base);
        p.lineTo(x + 6, base - 16);
        p.arcToPoint(
          Offset(x + w - 6, base - 16),
          radius: Radius.circular(w / 2),
          clockwise: false,
        );
        p.lineTo(x + w - 6, base);
      }
      x += w;
      i++;
    }
    p.lineTo(size.width, base);
    p.lineTo(size.width, size.height);
    p.close();
    // تلاشي الأفق على ٤٠dp من الطرفين عشان ولا مأذنة تتقص عند الإطار.
    final Rect skyRect = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.saveLayer(skyRect, Paint());
    canvas.drawPath(p, sky);
    canvas.drawRect(
      skyRect,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = const LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          colors: <Color>[
            Color(0x00000000),
            Color(0xFF000000),
            Color(0xFF000000),
            Color(0x00000000),
          ],
          stops: <double>[0.0, 0.12, 0.88, 1.0],
        ).createShader(skyRect),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// إطار ذهبي مزدوج بحواف مزخرفة صغيرة (لغة إطار المصحف).
class _DoubleFramePainter extends CustomPainter {
  _DoubleFramePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final Rect outer = Rect.fromLTWH(0.5, 0.5, size.width - 1, size.height - 1);
    final Rect inner = outer.deflate(5);
    canvas.drawRect(outer, stroke);
    canvas.drawRect(inner, stroke..strokeWidth = 0.8);

    // زخرفة زاوية صغيرة على الأربع زوايا.
    final Paint corner = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    const double arm = 14;
    for (final Offset o in <Offset>[
      outer.topLeft,
      outer.topRight,
      outer.bottomLeft,
      outer.bottomRight,
    ]) {
      final double sx = o.dx == outer.left ? 1 : -1;
      final double sy = o.dy == outer.top ? 1 : -1;
      final Path c = Path()
        ..moveTo(o.dx + sx * 2, o.dy + sy * (2 + arm))
        ..lineTo(o.dx + sx * 2, o.dy + sy * 2)
        ..lineTo(o.dx + sx * (2 + arm), o.dy + sy * 2)
        ..moveTo(o.dx + sx * 9, o.dy + sy * 9)
        ..lineTo(o.dx + sx * (9 + 5), o.dy + sy * 9)
        ..moveTo(o.dx + sx * 9, o.dy + sy * 9)
        ..lineTo(o.dx + sx * 9, o.dy + sy * (9 + 5));
      canvas.drawPath(c, corner);
    }
  }

  @override
  bool shouldRepaint(covariant _DoubleFramePainter oldDelegate) =>
      oldDelegate.color != color;
}
