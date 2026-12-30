import 'package:material_ui/material_ui.dart';

/// خامة المسبحة: بتغيّر لون الحبات والخلفية مع بعض، من غير أي صور جاهزة.
enum TasbihMaterial { royalOnyx, whiteMarble, emerald, wood }

extension TasbihMaterialInfo on TasbihMaterial {
  /// الاسم اللي بيتعرض للمستخدم.
  String get label => switch (this) {
        TasbihMaterial.royalOnyx => 'أسود ملكي',
        TasbihMaterial.whiteMarble => 'رخام أبيض',
        TasbihMaterial.emerald => 'أخضر زمردي',
        TasbihMaterial.wood => 'خشب',
      };

  /// وصف قصير للخامة في ورقة الاختيار.
  String get description => switch (this) {
        TasbihMaterial.royalOnyx => 'حبات داكنة بلمعة ذهبية على خلفية ليلية',
        TasbihMaterial.whiteMarble => 'حبات عاجية باردة بضوء فضي',
        TasbihMaterial.emerald => 'حبات زمردية خضراء بلمعة ذهبية',
        TasbihMaterial.wood => 'حبات خشبية دافئة بضوء مصباح',
      };

  /// المفتاح المحفوظ في التخزين.
  String get id => name;

  MisbahaPalette palette({required bool dark}) =>
      dark ? _dark(this) : _light(this);
}

/// ألوان حبة واحدة.
class BeadColors {
  const BeadColors({
    required this.highlight,
    required this.mid,
    required this.low,
    required this.rim,
    required this.rimAlpha,
    required this.specular,
    required this.shadow,
    required this.shadowAlpha,
    required this.glow,
    required this.glowColor,
  });

  final Color highlight;
  final Color mid;
  final Color low;
  final Color rim;
  final double rimAlpha;
  final double specular;
  final Color shadow;
  final double shadowAlpha;
  final double glow;
  final Color glowColor;

  BeadColors active() => BeadColors(
        highlight: highlight,
        mid: mid,
        low: low,
        rim: rim,
        rimAlpha: (rimAlpha + 0.18).clamp(0.0, 1.0),
        specular: (specular + 0.15).clamp(0.0, 1.0),
        shadow: shadow,
        shadowAlpha: shadowAlpha,
        glow: glow <= 0 ? 0.14 : glow + 0.10,
        glowColor: glowColor,
      );
}

/// ألوان الخلفية والعنقود لخامة واحدة في وضع واحد.
class MisbahaPalette {
  const MisbahaPalette({
    required this.bgTop,
    required this.bgBottom,
    required this.warm,
    required this.warmAlpha,
    required this.cool,
    required this.coolAlpha,
    required this.vignette,
    required this.vignetteAlpha,
    required this.cord,
    required this.cordHighlight,
    required this.lit,
    required this.unlit,
    required this.goldRing,
  });

  final Color bgTop;
  final Color bgBottom;
  final Color warm;
  final double warmAlpha;
  final Color cool;
  final double coolAlpha;
  final Color vignette;
  final double vignetteAlpha;
  final Color cord;
  final Color cordHighlight;
  final BeadColors lit;
  final BeadColors unlit;

  /// لون الحلقة الذهبية الرفيعة على الحبات المعدودة — عشان العدّ يبان على
  /// أي خامة، حتى لو لون الحبة قريب من لون اللي بعدها.
  final Color goldRing;
}

const Color _gold = Color(0xFFC9A227);
const Color _goldBright = Color(0xFFE0C158);
const Color _goldDeep = Color(0xFF8A6A16);
const Color _moon = Color(0xFF9CC4FF);
const Color _black = Color(0xFF000000);
const Color _white = Color(0xFFFFFFFF);

MisbahaPalette _dark(TasbihMaterial m) => switch (m) {
      TasbihMaterial.royalOnyx => const MisbahaPalette(
          bgTop: Color(0xFF0A0A0B),
          bgBottom: Color(0xFF14110A),
          warm: _gold,
          warmAlpha: 0.26,
          cool: Color(0xFF5B8FD6),
          coolAlpha: 0.13,
          vignette: _black,
          vignetteAlpha: 0.42,
          cord: Color(0xFF1B1B1F),
          cordHighlight: Color(0x22FFFFFF),
          lit: BeadColors(
            highlight: Color(0xFFFFEDB4),
            mid: Color(0xFFD3A63A),
            low: Color(0xFF4A3403),
            rim: _moon,
            rimAlpha: 0.30,
            specular: 0.90,
            shadow: _black,
            shadowAlpha: 0.55,
            glow: 0.10,
            glowColor: _goldBright,
          ),
          unlit: BeadColors(
            highlight: Color(0xFF3A3A42),
            mid: Color(0xFF26262C),
            low: Color(0xFF0C0C0F),
            rim: _goldBright,
            rimAlpha: 0.16,
            specular: 0.22,
            shadow: _black,
            shadowAlpha: 0.50,
            glow: 0,
            glowColor: _goldBright,
          ),
          goldRing: _goldBright,
        ),
      TasbihMaterial.whiteMarble => const MisbahaPalette(
          bgTop: Color(0xFF0B0C0E),
          bgBottom: Color(0xFF15171B),
          warm: Color(0xFFDCE3EE),
          warmAlpha: 0.14,
          cool: Color(0xFF7FA8D9),
          coolAlpha: 0.18,
          vignette: _black,
          vignetteAlpha: 0.45,
          cord: Color(0xFF22242A),
          cordHighlight: Color(0x22FFFFFF),
          lit: BeadColors(
            highlight: _white,
            mid: Color(0xFFDCE1E8),
            low: Color(0xFF6E7885),
            rim: Color(0xFFFFE9A8),
            rimAlpha: 0.35,
            specular: 0.95,
            shadow: _black,
            shadowAlpha: 0.50,
            glow: 0.10,
            glowColor: Color(0xFFE7EEF8),
          ),
          unlit: BeadColors(
            highlight: Color(0xFF4C525C),
            mid: Color(0xFF2E323A),
            low: Color(0xFF101216),
            rim: Color(0xFFFFE9A8),
            rimAlpha: 0.18,
            specular: 0.22,
            shadow: _black,
            shadowAlpha: 0.48,
            glow: 0,
            glowColor: Color(0xFFE7EEF8),
          ),
          goldRing: Color(0xFFE8C46A),
        ),
      TasbihMaterial.emerald => const MisbahaPalette(
          bgTop: Color(0xFF050B08),
          bgBottom: Color(0xFF0A1410),
          warm: Color(0xFF6FE0A8),
          warmAlpha: 0.14,
          cool: Color(0xFF3E7F63),
          coolAlpha: 0.18,
          vignette: _black,
          vignetteAlpha: 0.46,
          cord: Color(0xFF12241B),
          cordHighlight: Color(0x22FFFFFF),
          lit: BeadColors(
            highlight: Color(0xFFD9FFEA),
            mid: Color(0xFF2E9E6B),
            low: Color(0xFF0A3323),
            rim: Color(0xFFFFE9A8),
            rimAlpha: 0.28,
            specular: 0.90,
            shadow: _black,
            shadowAlpha: 0.52,
            glow: 0.10,
            glowColor: Color(0xFF6FE0A8),
          ),
          unlit: BeadColors(
            highlight: Color(0xFF2A3A32),
            mid: Color(0xFF17211C),
            low: Color(0xFF070B09),
            rim: Color(0xFF6FE0A8),
            rimAlpha: 0.16,
            specular: 0.20,
            shadow: _black,
            shadowAlpha: 0.48,
            glow: 0,
            glowColor: Color(0xFF6FE0A8),
          ),
          goldRing: Color(0xFFFFE9A8),
        ),
      TasbihMaterial.wood => const MisbahaPalette(
          bgTop: Color(0xFF0C0806),
          bgBottom: Color(0xFF191009),
          warm: Color(0xFFE0A25A),
          warmAlpha: 0.22,
          cool: Color(0xFF5B8FD6),
          coolAlpha: 0.10,
          vignette: _black,
          vignetteAlpha: 0.44,
          cord: Color(0xFF241812),
          cordHighlight: Color(0x22FFFFFF),
          lit: BeadColors(
            highlight: Color(0xFFFFE7C4),
            mid: Color(0xFFB87333),
            low: Color(0xFF3A1E08),
            rim: Color(0xFFFFD79A),
            rimAlpha: 0.26,
            specular: 0.85,
            shadow: _black,
            shadowAlpha: 0.55,
            glow: 0.10,
            glowColor: Color(0xFFE0A25A),
          ),
          unlit: BeadColors(
            highlight: Color(0xFF3E2E24),
            mid: Color(0xFF261A13),
            low: Color(0xFF0C0806),
            rim: Color(0xFFE0A25A),
            rimAlpha: 0.16,
            specular: 0.20,
            shadow: _black,
            shadowAlpha: 0.50,
            glow: 0,
            glowColor: Color(0xFFE0A25A),
          ),
          goldRing: Color(0xFFFFD79A),
        ),
    };

MisbahaPalette _light(TasbihMaterial m) => switch (m) {
      TasbihMaterial.royalOnyx => const MisbahaPalette(
          bgTop: Color(0xFFFBF8F2),
          bgBottom: Color(0xFFEDE4D2),
          warm: _gold,
          warmAlpha: 0.26,
          cool: Color(0xFF7FA8D9),
          coolAlpha: 0.10,
          vignette: Color(0xFF6B5B33),
          vignetteAlpha: 0.16,
          cord: Color(0xFFD8CDB6),
          cordHighlight: Color(0x66FFFFFF),
          lit: BeadColors(
            highlight: Color(0xFFFFF8E2),
            mid: _gold,
            low: Color(0xFF6B4E06),
            rim: Color(0xFF8FB6E8),
            rimAlpha: 0.22,
            specular: 0.95,
            shadow: Color(0xFF6B5A2E),
            shadowAlpha: 0.26,
            glow: 0.07,
            glowColor: _gold,
          ),
          unlit: BeadColors(
            highlight: _white,
            mid: Color(0xFFE7DFCE),
            low: Color(0xFFB6AB92),
            rim: _goldDeep,
            rimAlpha: 0.14,
            specular: 0.70,
            shadow: Color(0xFF6B5A2E),
            shadowAlpha: 0.22,
            glow: 0,
            glowColor: _gold,
          ),
          goldRing: _gold,
        ),
      TasbihMaterial.whiteMarble => const MisbahaPalette(
          bgTop: Color(0xFFFCFCFA),
          bgBottom: Color(0xFFE9EBE6),
          warm: _gold,
          warmAlpha: 0.14,
          cool: Color(0xFF7FA8D9),
          coolAlpha: 0.12,
          vignette: Color(0xFF6B665C),
          vignetteAlpha: 0.14,
          cord: Color(0xFFCFD3CB),
          cordHighlight: Color(0x77FFFFFF),
          lit: BeadColors(
            highlight: _white,
            mid: Color(0xFFDFE3E8),
            low: Color(0xFF9AA1AB),
            rim: _gold,
            rimAlpha: 0.20,
            specular: 0.95,
            shadow: Color(0xFF5B6068),
            shadowAlpha: 0.22,
            glow: 0.06,
            glowColor: Color(0xFFBFC7D2),
          ),
          unlit: BeadColors(
            highlight: _white,
            mid: Color(0xFFEFF0EC),
            low: Color(0xFFC3C6C0),
            rim: _goldDeep,
            rimAlpha: 0.12,
            specular: 0.65,
            shadow: Color(0xFF5B6068),
            shadowAlpha: 0.18,
            glow: 0,
            glowColor: Color(0xFFBFC7D2),
          ),
          goldRing: _goldDeep,
        ),
      TasbihMaterial.emerald => const MisbahaPalette(
          bgTop: Color(0xFFF6FAF6),
          bgBottom: Color(0xFFE2EDE4),
          warm: Color(0xFF2E9E6B),
          warmAlpha: 0.14,
          cool: Color(0xFF7FA8D9),
          coolAlpha: 0.10,
          vignette: Color(0xFF2E4A3A),
          vignetteAlpha: 0.14,
          cord: Color(0xFFC9D6CC),
          cordHighlight: Color(0x66FFFFFF),
          lit: BeadColors(
            highlight: Color(0xFFEAFFF4),
            mid: Color(0xFF2E9E6B),
            low: Color(0xFF1B5C3E),
            rim: _gold,
            rimAlpha: 0.18,
            specular: 0.90,
            shadow: Color(0xFF24402F),
            shadowAlpha: 0.24,
            glow: 0.07,
            glowColor: Color(0xFF2E9E6B),
          ),
          unlit: BeadColors(
            highlight: _white,
            mid: Color(0xFFE4EDE5),
            low: Color(0xFFBCC9BE),
            rim: Color(0xFF2E9E6B),
            rimAlpha: 0.12,
            specular: 0.65,
            shadow: Color(0xFF24402F),
            shadowAlpha: 0.20,
            glow: 0,
            glowColor: Color(0xFF2E9E6B),
          ),
          goldRing: _goldDeep,
        ),
      TasbihMaterial.wood => const MisbahaPalette(
          bgTop: Color(0xFFFBF6EE),
          bgBottom: Color(0xFFEFE0C9),
          warm: Color(0xFFC98A45),
          warmAlpha: 0.24,
          cool: Color(0xFF7FA8D9),
          coolAlpha: 0.08,
          vignette: Color(0xFF6B4A2A),
          vignetteAlpha: 0.16,
          cord: Color(0xFFD9C4A8),
          cordHighlight: Color(0x66FFFFFF),
          lit: BeadColors(
            highlight: Color(0xFFFFF0D8),
            mid: Color(0xFFB87333),
            low: Color(0xFF6B3A10),
            rim: _gold,
            rimAlpha: 0.18,
            specular: 0.85,
            shadow: Color(0xFF5A3A1A),
            shadowAlpha: 0.26,
            glow: 0.07,
            glowColor: Color(0xFFC98A45),
          ),
          unlit: BeadColors(
            highlight: _white,
            mid: Color(0xFFF2E7D6),
            low: Color(0xFFC6B199),
            rim: Color(0xFF8A5A20),
            rimAlpha: 0.14,
            specular: 0.65,
            shadow: Color(0xFF5A3A1A),
            shadowAlpha: 0.22,
            glow: 0,
            glowColor: Color(0xFFC98A45),
          ),
          goldRing: Color(0xFF8A5A20),
        ),
    };

/// بيرجّع الخامة من المفتاح المحفوظ، أو «أسود ملكي» لو المفتاح مش معروف.
TasbihMaterial tasbihMaterialById(String? id) {
  for (final TasbihMaterial m in TasbihMaterial.values) {
    if (m.id == id) return m;
  }
  return TasbihMaterial.royalOnyx;
}
