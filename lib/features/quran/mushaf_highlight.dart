import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:material_ui/material_ui.dart' show Rect;

import 'mushaf_layout.dart';

/// صفوف صفحة مطبوعة كما هي مقيسة على الصورة نفسها.
///
/// الصفحة فيها ١٥ سطر، بس مش كلها نص: شريط السورة والبسملة صفوف كمان،
/// وصفحة الفاتحة ٨ صفوف مش ١٥. فعدد الصفوف بيتاخد من `mushaf_layout.json`
/// (اللي بيعرف كل سطر نوعه)، والارتفاع من قياس الحبر في الصورة.
class MushafRowMap {
  MushafRowMap({
    required this.pages,
    required this.width,
    required this.height,
  });

  static const String assetPath = 'assets/data/mushaf_lines.json';

  /// صفوف كل صفحة بالبكسل على كانفس [width]×[height].
  final Map<int, List<Rect>> pages;
  final double width;
  final double height;

  /// الصفحات اللي القياس فيها أكيد. الباقي اتحسب بشبكة تقديرية، ومابيتحطلوش
  /// تظليل لأن التظليل الغلط على آية أسوأ من مفيش تظليل.
  final Set<int> _unreliable = <int>{};

  bool isReliable(int page) => pages.containsKey(page) && !_unreliable.contains(page);

  List<Rect> rowsOf(int page) => pages[page] ?? const <Rect>[];

  static Future<MushafRowMap?> load([AssetBundle? bundle]) async {
    final AssetBundle from = bundle ?? rootBundle;
    String raw;
    try {
      raw = await from.loadString(assetPath);
    } catch (_) {
      return null;
    }
    final Object? decoded = jsonDecode(raw);
    if (decoded is! Map) return null;
    final Object? rawPages = decoded['pages'];
    if (rawPages is! Map) return null;
    final double w = (decoded['width'] as num?)?.toDouble() ?? 1080;
    final double h = (decoded['height'] as num?)?.toDouble() ?? 1609;
    final Map<int, List<Rect>> out = <int, List<Rect>>{};
    final Set<int> unreliable = <int>{};
    for (final MapEntry<Object?, Object?> e in rawPages.entries) {
      final int? page = int.tryParse('${e.key}');
      final Object? value = e.value;
      if (page == null || value is! Map) continue;
      final Object? rowsRaw = value['rows'];
      if (rowsRaw is! List) continue;
      final List<Rect> rows = <Rect>[];
      for (final Object? r in rowsRaw) {
        if (r is! List || r.length < 2) continue;
        final double top = (r[0] as num).toDouble();
        final double bottom = (r[1] as num).toDouble();
        if (bottom <= top) continue;
        rows.add(Rect.fromLTRB(0, top, w, bottom));
      }
      if (rows.length < 5) continue;
      out[page] = rows;
      if (value['exact'] == false) unreliable.add(page);
    }
    if (out.isEmpty) return null;
    final MushafRowMap map = MushafRowMap(pages: out, width: w, height: h);
    map._unreliable.addAll(unreliable);
    return map;
  }
}

/// أول وآخر صف بيغطّي الآية [ayah] في [page]، بالسطور الكاملة.
///
/// الآية بتبدأ عند السطر اللي انتهت فيه الآية اللي قبلها (لأنها ممكن تشاركها
/// السطر)، وبتنتهي عند السطر اللي فيه نهاية الآية نفسها. النتيجة بالسطور
/// مش بالكلمات، فالتظليل بيغطي السطر كله — أصدق من مستطيل بيحاول يخمّن
/// مكان الكلمة.
({int first, int last})? rowsForAyah(MushafPage page, int ayah) {
  int? end;
  int? previousEnd;
  // هل الآية السابقة خلصت عند آخر كلمة في سطرها؟ لو آه، الآية الجديدة بتبدأ
  // من السطر اللي بعده، ومفيش سطر مشترك يتظلّل.
  bool previousEndsLine = false;
  for (int i = 0; i < page.lines.length; i++) {
    final MushafLine line = page.lines[i];
    for (int w = 0; w < line.words.length; w++) {
      final int? a = line.words[w].ayah;
      if (a == null) continue;
      if (a == ayah) {
        end ??= i;
      } else if (a < ayah) {
        previousEnd = i;
        previousEndsLine = w == line.words.length - 1;
      }
    }
    if (end != null) break;
  }
  if (end == null) return null;
  int first = 0;
  if (previousEnd != null && previousEnd < end) {
    first = previousEndsLine ? previousEnd + 1 : previousEnd;
  }
  if (first > end) first = end;
  return (first: first, last: end);
}

/// مستطيل التظليل في إحداثيات الصورة (بكسل)، أو null لو مفيش قياس موثوق.
Rect? highlightRectFor({
  required MushafRowMap rows,
  required MushafPage page,
  required int ayah,
}) {
  if (!rows.isReliable(page.number)) return null;
  final ({int first, int last})? span = rowsForAyah(page, ayah);
  if (span == null) return null;
  final List<Rect> all = rows.rowsOf(page.number);
  if (all.isEmpty) return null;
  final int first = span.first.clamp(0, all.length - 1);
  final int last = span.last.clamp(0, all.length - 1);
  if (last < first) return null;
  return Rect.fromLTRB(0, all[first].top, rows.width, all[last].bottom);
}
