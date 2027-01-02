// لمس الآية على صفحة الصورة.
//
// الصفحة على الجهاز لسه صورة مطبوعة، ومفيش ليها ملف أشكال. اللي عندنا هو
// تخطيط QUL: كل كلمة بنصها ورقم الآية اللي بتنتهي عندها، ١٥ سطر في الصفحة.
// اللي بيلمس بيستهدف **سطر** مش حرف، فخانة لكل سطر (الميل ÷ ١٥) وخانة لكل
// كلمة جوه السطر بنسبة طولها كفاية عشان يفتح الآية الصح.
//
// الصفحات اللي عدد سطورها مش ١٥ (صفحة الفاتحة وأول صفحة البقرة، لأن الترويسة
// المزخرفة واخدة مكان سطور) مش بتتحسب هنا: خانة على شبكة غلط بتفتح آية غلط،
// وده أسوأ من مفيش لمس. الصفحتين دول بيتحلّوا في مسار الرسم.
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show AssetBundle, ByteData, rootBundle;

import 'mushaf_ayah_overlay.dart';
import 'mushaf_layout.dart';

class MushafImageAyahs {
  MushafImageAyahs._();

  /// أشكال الآيات على صورة الصفحة.
  ///
  /// [inkBox] مكان كتلة النص في الصورة بنسب ٠..١ (من غير هوامش الصورة).
  /// [linesPerPage] عدد سطور الطبع: ١٥ في مصحف المدينة.
  static MushafPageShapes shapes({
    required int page,
    required MushafPage layout,
    required Rect inkBox,
    int linesPerPage = 15,
  }) {
    const List<MushafAyahShape> none = <MushafAyahShape>[];
    if (linesPerPage <= 0 || layout.lines.length != linesPerPage) {
      return MushafPageShapes(page: page, ayahs: none);
    }
    if (inkBox.width <= 0 || inkBox.height <= 0) {
      return MushafPageShapes(page: page, ayahs: none);
    }

    final double bandHeight = inkBox.height / linesPerPage;
    int? surah;

    // (سطر، خانة الكلمة، رقم الآية أو null، السورة) لكل كلمة على الصفحة.
    final List<(int, Rect, int?, int?)> words = <(int, Rect, int?, int?)>[];
    for (int i = 0; i < layout.lines.length; i++) {
      final MushafLine line = layout.lines[i];
      if (line.isSurahName && line.surahNumber != null) {
        surah = line.surahNumber;
        continue;
      }
      if (line.type != 'ayah' || line.words.isEmpty) continue;
      int chars = 0;
      for (final MushafWord w in line.words) {
        chars += w.text.runes.length;
      }
      if (chars == 0) continue;
      final double top = inkBox.top + i * bandHeight;
      final double bottom = top + bandHeight;
      // الكلمات من اليمين للشمال: أول كلمة في القراءة على حرف اليمين.
      double right = inkBox.right;
      for (final MushafWord word in line.words) {
        final double width = inkBox.width * word.text.runes.length / chars;
        words.add((i, Rect.fromLTRB(right - width, top, right, bottom),
            word.ayah, surah));
        right -= width;
      }
    }
    if (words.isEmpty) return MushafPageShapes(page: page, ayahs: none);

    // نفس قاعدة الرسم: الكلمة بتنتمي لأقرب آية بتقفل عندها أو بعدها، فاللي
    // في آخر السطر وبيكمّل في اللي بعده بيتحسب على الآية الجاية مش اللي فاتت.
    final List<int?> assigned = List<int?>.filled(words.length, null);
    int? next;
    for (int i = words.length - 1; i >= 0; i--) {
      if (words[i].$3 != null) next = words[i].$3;
      assigned[i] = next;
    }

    final List<MushafAyahShape> out = <MushafAyahShape>[];
    for (int i = 0; i < words.length; i++) {
      final int? ayah = assigned[i];
      if (ayah == null) continue;
      final int? wordSurah = words[i].$4;
      final Rect r = words[i].$2;
      final int at = out.indexWhere((MushafAyahShape s) =>
          s.ayah == ayah && s.surah == wordSurah);
      if (at < 0) {
        out.add(MushafAyahShape(
          ayah: ayah,
          surah: wordSurah,
          polygon: const <Offset>[],
          lines: <Rect>[r],
        ));
        continue;
      }
      // نفس الآية على نفس السطر: بتوسّع الخانة. على سطر تاني: خانة جديدة،
      // عشان التظليل يترسم سطر سطر مش بلوك.
      final List<Rect> lines = out[at].lines;
      final int sameLine =
          lines.indexWhere((Rect l) => (l.top - r.top).abs() < 1e-6);
      final List<Rect> updated = <Rect>[...lines];
      if (sameLine >= 0) {
        final Rect old = lines[sameLine];
        updated[sameLine] = Rect.fromLTRB(
          r.left < old.left ? r.left : old.left,
          old.top,
          r.right > old.right ? r.right : old.right,
          old.bottom,
        );
      } else {
        updated.add(r);
      }
      out[at] = MushafAyahShape(
        ayah: ayah,
        surah: wordSurah,
        polygon: const <Offset>[],
        lines: updated,
      );
    }
    return MushafPageShapes(page: page, ayahs: out);
  }
}

/// كتلة النص المقيسة لكل صفحة في صورة الصفحة (١٠٨٠×٢١٦٠)، بنسب ٠..١.
///
/// الأرقام من `assets/data/mushaf_crop.json` — مقيسة من صور الصفحات نفسها،
/// مش نسبة مفترضة. الخانة اللي بتتحسب على نسبة مفترضة بتفتح الآية اللي جنبها
/// على نص الصفحات.
class MushafTextBlocks {
  MushafTextBlocks._(this._boxes);

  final Map<int, Rect> _boxes;

  static const String assetPath = 'assets/data/mushaf_crop.json';

  static MushafTextBlocks? _cached;

  Rect? boxFor(int page) => _boxes[page];

  static Future<MushafTextBlocks?> load([AssetBundle? bundle]) async {
    final MushafTextBlocks? cached = _cached;
    if (cached != null) return cached;
    try {
      final ByteData data = await (bundle ?? rootBundle).load(assetPath);
      final Map<String, dynamic> json =
          jsonDecode(utf8.decode(data.buffer.asUint8List())) as Map<String, dynamic>;
      final List<dynamic> size = (json['size'] as List<dynamic>?) ?? <dynamic>[1080, 2160];
      final double w = (size[0] as num).toDouble();
      final double h = (size[1] as num).toDouble();
      final Map<String, dynamic> pages =
          (json['pages'] as Map).cast<String, dynamic>();
      final Map<int, Rect> boxes = <int, Rect>{};
      for (final MapEntry<String, dynamic> e in pages.entries) {
        final Object? text = (e.value as Map)['text'];
        if (text is! List || text.length < 4) continue;
        final double x0 = (text[0] as num).toDouble();
        final double y0 = (text[1] as num).toDouble();
        final double x1 = (text[2] as num).toDouble();
        final double y1 = (text[3] as num).toDouble();
        if (x1 <= x0 || y1 <= y0) continue;
        boxes[int.parse(e.key)] =
            Rect.fromLTRB(x0 / w, y0 / h, x1 / w, y1 / h);
      }
      if (boxes.isEmpty) return null;
      return _cached = MushafTextBlocks._(boxes);
    } catch (_) {
      return null;
    }
  }
}
