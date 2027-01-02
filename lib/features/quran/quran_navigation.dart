import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, ByteData, rootBundle;

/// نقطة تنقّل في المصحف: رقم البداية (ربع/حزب/صفحة) وأول آية فيها.
class QuranNavPoint {
  const QuranNavPoint({
    required this.index,
    required this.surah,
    required this.ayah,
  });

  final int index;
  final int surah;
  final int ayah;
}

/// فهرس التنقّل: ٢٤٠ ربعًا، ٦٠ حزبًا، ٦٠٤ صفحة.
///
/// الأرقام دي بيانات تنقّل مش نص قرآني: النص في التطبيق من تنزيل، والخريطة
/// من Quran.com API v4 (rub_el_hizb_number وhizb_number وpage_number)،
/// ومكتوب مصدرها في نفس الملف.
/// آخر آية في الربع اللي فيه [ayah] جوه السورة [surah].
///
/// الربع بيربط آية بآية جوه السورة زي الجزء والصفحة؛ لو الربع بيكمّل في
/// السورة اللي بعدها، النطاق بيقف عند آخر آية في السورة الحالية.
int rubEndFor(
  List<QuranNavPoint> rubs, {
  required int surah,
  required int ayah,
  required int last,
}) {
  for (final QuranNavPoint r in rubs) {
    if (r.surah == surah && r.ayah > ayah) return (r.ayah - 1).clamp(1, last);
    if (r.surah > surah) return last;
  }
  return last;
}

class QuranNavigation {
  const QuranNavigation({
    required this.rubs,
    required this.hizbs,
    required this.pages,
    required this.source,
  });

  final List<QuranNavPoint> rubs;
  final List<QuranNavPoint> hizbs;
  final List<QuranNavPoint> pages;
  final String source;

  static const String assetPath = 'assets/quran/navigation.json';

  static Future<QuranNavigation> load([AssetBundle? bundle]) async {
    final AssetBundle from = bundle ?? rootBundle;
    final ByteData data = await from.load(assetPath);
    final Object? decoded = jsonDecode(
      utf8.decode(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes)),
    );
    if (decoded is! Map) {
      return const QuranNavigation(
        rubs: <QuranNavPoint>[],
        hizbs: <QuranNavPoint>[],
        pages: <QuranNavPoint>[],
        source: '',
      );
    }
    return QuranNavigation(
      rubs: _points(decoded['rub_starts']),
      hizbs: _points(decoded['hizb_starts']),
      pages: _points(decoded['page_starts']),
      source: (decoded['source'] as String? ?? '').trim(),
    );
  }

  static List<QuranNavPoint> _points(Object? raw) {
    if (raw is! Map) return const <QuranNavPoint>[];
    final List<QuranNavPoint> out = <QuranNavPoint>[];
    for (final MapEntry<Object?, Object?> e in raw.entries) {
      final int? index = int.tryParse('${e.key}');
      final Object? v = e.value;
      if (index == null || v is! Map) continue;
      final int surah = (v['surah'] as num?)?.toInt() ?? 0;
      final int ayah = (v['ayah'] as num?)?.toInt() ?? 0;
      if (surah < 1 || ayah < 1) continue;
      out.add(QuranNavPoint(index: index, surah: surah, ayah: ayah));
    }
    out.sort((QuranNavPoint a, QuranNavPoint b) => a.index.compareTo(b.index));
    return out;
  }
}
