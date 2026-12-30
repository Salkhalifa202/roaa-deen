// ثلاث لغات بصرية لواجهة المصحف: الشريط العلوي والسفلي والإطار.
//
// كل لغة بتغيّر: أرضية الشاشة حول الإطار، وورق الصفحة، وصورة الإطار، وصورة
// شريط السورة، وألوان الأشرطة. الصفحة نفسها (صورة المصحف المطبوعة) ما
// بتتغيّرش في التلاتة — اللي بيتغيّر هو الحِلْية حوالينها.
//
// الإطارات والأشرطة كلها من `quran-ws/quran-assets` (ترخيص KFGQPC، مسجّل
// confirmed: كل الاستخدام ما عدا الطبع جوه السعودية)، معاد تلوينها بالـCSS
// على نفس فئات اللوحة اللي في الملف الأصلي — مش رسومات من عندنا.
import 'package:material_ui/material_ui.dart';

/// لغة بصرية واحدة لواجهة المصحف.
class MushafStyle {
  const MushafStyle({
    required this.id,
    required this.label,
    required this.ground,
    required this.paper,
    required this.frameAsset,
    required this.bandAsset,
    required this.barColor,
    required this.barText,
    required this.barAccent,
    required this.hairline,
    required this.barDivider,
  });

  final String id;
  final String label;

  /// الأرضية حوالين الإطار.
  final Color ground;

  /// لون ورق الصفحة تحت الصورة (الصورة نفسها بيضا).
  final Color paper;

  final String frameAsset;
  final String bandAsset;

  final Color barColor;
  final Color barText;
  final Color barAccent;

  /// الخط الشعري الذهبي الفاصل.
  final Color hairline;

  /// هل الشريط السفلي بيحمل زخرفة فاصلة بين الأقسام.
  final bool barDivider;

  static const MushafStyle emerald = MushafStyle(
    id: 'emerald',
    label: 'زمردي ملكي',
    ground: Color(0xFF0A2E24),
    paper: Color(0xFFFFFDF7),
    frameAsset: 'assets/quran/frame/frame_emerald.png',
    bandAsset: 'assets/quran/surah_bands/band_emerald.png',
    barColor: Color(0xFF0A2E24),
    barText: Color(0xFFE8D9A8),
    barAccent: Color(0xFFC9A227),
    hairline: Color(0xFFC9A227),
    barDivider: true,
  );

  static const MushafStyle tezhip = MushafStyle(
    id: 'tezhip',
    label: 'مذهّب (تذهيب)',
    ground: Color(0xFFF3E6C8),
    paper: Color(0xFFFBF3E0),
    frameAsset: 'assets/quran/frame/frame_tezhip.png',
    bandAsset: 'assets/quran/surah_bands/band_tezhip.png',
    barColor: Color(0xFFF3E6C8),
    barText: Color(0xFF4A3A22),
    barAccent: Color(0xFF8A6D2F),
    hairline: Color(0xFFB08D3F),
    barDivider: true,
  );

  static const MushafStyle minimal = MushafStyle(
    id: 'minimal',
    label: 'فخم بسيط',
    ground: Color(0xFF0E1512),
    paper: Color(0xFFFBFBF8),
    frameAsset: 'assets/quran/frame/frame_minimal.png',
    bandAsset: 'assets/quran/surah_bands/band_minimal.png',
    barColor: Color(0xFF0E1512),
    barText: Color(0xFFD8C58A),
    barAccent: Color(0xFFC8A75B),
    hairline: Color(0xFFC8A75B),
    barDivider: false,
  );

  static const List<MushafStyle> all = <MushafStyle>[emerald, tezhip, minimal];

  static MushafStyle byId(String? id) {
    for (final MushafStyle s in all) {
      if (s.id == id) return s;
    }
    return emerald;
  }

  bool get isLight => paper.computeLuminance() > 0.6;
}
