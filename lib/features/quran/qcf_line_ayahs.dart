// ربط حروف سطر QCF بأرقام الآيات.
//
// نص الصفحة المشفّر مالوش أرقام آيات: السطر سلسلة نقاط كود. أما تخطيط QUL
// (`mushaf_layout.json`) فعنده كل كلمة ورقم الآية اللي بتنتهي عندها.
//
// القاعدة اللي الكود كله مبني عليها: الكلمة بتنتمي للآية اللي بتقفل **عندها
// أو بعدها**. يعني سطر كامل جوه آية طويلة مالوش رقم، وبياخد رقم الآية اللي
// هتقفل في السطر اللي بعده. من غير القاعدة دي، الآية اللي بتكمل على سطرين
// بتطلع من غير شكل على السطر الأول، واللمس بيتصرف كأنها مش موجودة.
import 'package:material_ui/material_ui.dart';

import 'mushaf_ayah_overlay.dart';
import 'mushaf_layout.dart';
import 'qcf_line.dart';

/// آية على سطر: الرقم وأول حرف وآخر حرف (بنظام فهارس الحروف في السطر).
class QcfLineAyah {
  const QcfLineAyah({
    required this.ayah,
    required this.start,
    required this.end,
  });

  final int ayah;
  final int start;
  final int end;

  @override
  String toString() => 'ayah $ayah: $start..$end';
}

class QcfLineAyahs {
  QcfLineAyahs._();

  /// تقسيم [runeCount] حرف على آيات [line]، والكلمات اللي قبل أول رقم آية
  /// بتاخد [carry] (الآية اللي كانت مفتوحة من السطر اللي قبله).
  static List<QcfLineAyah> align(MushafLine line, int runeCount, {int? carry}) {
    if (runeCount <= 0 || line.words.isEmpty) return const <QcfLineAyah>[];
    final List<List<MushafWord>> groups = _groups(line);
    final List<int?> ayahs = <int?>[
      for (int i = 0; i < groups.length; i++)
        _ayahOf(groups[i]) ?? (i == groups.length - 1 ? carry : null),
    ];
    // آخر مجموعة مقطوعة: بتنتمي للآية اللي جاية، ومش معروفة هنا.
    if (ayahs.last == null) return const <QcfLineAyah>[];
    // أي مجموعة لسه من غير رقم: بتاخد رقم أول مجموعة بعدها (الآية اللي
    // هتقفل بعدها) — وده بيحصل لما السطر يبدأ جوه آية ويكمّل فيها.
    int? next;
    for (int i = ayahs.length - 1; i >= 0; i--) {
      if (ayahs[i] == null) {
        ayahs[i] = next;
      } else {
        next = ayahs[i];
      }
    }
    if (ayahs.any((int? a) => a == null)) return const <QcfLineAyah>[];
    return _allocate(
      <int>[for (int i = 0; i < groups.length; i++) _runes(groups[i])],
      <int>[for (final int? a in ayahs) a!],
      runeCount,
    );
  }

  /// تقسيم صفحة كاملة سطر سطر.
  ///
  /// [runeCounts] عدد حروف كل سطر آية بالترتيب. الآية اللي بتكمل من الصفحة
  /// اللي قبلها بتاخد رقمها من أول آية بتقفل في الصفحة دي، وده اللي بيمنع
  /// أي سطر يطلع من غير آية.
  static List<List<QcfLineAyah>> spansForPage({
    required List<MushafLine> lines,
    required List<int> runeCounts,
  }) {
    if (lines.length != runeCounts.length) return const <List<QcfLineAyah>>[];
    // (سطر، حروف المجموعة، رقم الآية أو null) لكل مجموعات الصفحة بالترتيب.
    final List<(int, int, int?)> flat = <(int, int, int?)>[];
    for (int i = 0; i < lines.length; i++) {
      for (final List<MushafWord> g in _groups(lines[i])) {
        flat.add((i, _runes(g), _ayahOf(g)));
      }
    }
    if (flat.isEmpty) return const <List<QcfLineAyah>>[];
    // من الآخر: كل مجموعة بتاخد رقم أقرب آية بتقفل عندها أو بعدها.
    int? next;
    final List<int?> ayahs = List<int?>.filled(flat.length, null);
    for (int i = flat.length - 1; i >= 0; i--) {
      if (flat[i].$3 != null) next = flat[i].$3;
      ayahs[i] = next;
    }
    if (ayahs.any((int? a) => a == null)) return const <List<QcfLineAyah>>[];

    final List<List<QcfLineAyah>> out = <List<QcfLineAyah>>[];
    int cursor = 0;
    for (int line = 0; line < lines.length; line++) {
      final List<int> lengths = <int>[];
      final List<int> nums = <int>[];
      while (cursor < flat.length && flat[cursor].$1 == line) {
        lengths.add(flat[cursor].$2);
        nums.add(ayahs[cursor]!);
        cursor++;
      }
      out.add(_allocate(lengths, nums, runeCounts[line]));
    }
    return out;
  }

  /// مجموعات الكلمات: كل مجموعة بتنتهي عند كلمة عليها رقم آية.
  static List<List<MushafWord>> _groups(MushafLine line) {
    final List<List<MushafWord>> groups = <List<MushafWord>>[];
    List<MushafWord> current = <MushafWord>[];
    for (final MushafWord word in line.words) {
      current.add(word);
      if (word.ayah != null) {
        groups.add(current);
        current = <MushafWord>[];
      }
    }
    if (current.isNotEmpty) groups.add(current);
    return groups;
  }

  static int? _ayahOf(List<MushafWord> group) {
    for (final MushafWord w in group) {
      if (w.ayah != null) return w.ayah;
    }
    return null;
  }

  static int _runes(List<MushafWord> group) {
    int n = 0;
    for (final MushafWord w in group) {
      n += w.text.runes.length;
    }
    return n;
  }

  /// توزيع [runeCount] حرف على المجموعات بنسبة طول كل واحدة، وضمان حرف
  /// واحد على الأقل لكل مجموعة، والمجموع بالظبط [runeCount].
  ///
  /// **الترتيب معكوس عن قصد**: نص QCF مخزّن بترتيب الرسم (أول حرف في السلسلة
  /// هو آخر حاجة على الشمال)، فالكلمة الأولى في القراءة هي آخر حرف في
  /// السلسلة. الدليل إن رقم الآية (الوردية) أول حرف في السلسلة وبيظهر على
  /// شمال السطر في golden `full_s1`. لو حد شال العكس ده، كل آية هتاخد حروف
  /// الجارة بتاعتها واللمس هيفتح آية غلط — والاختبارات هتفضل خضرا.
  static List<QcfLineAyah> _allocate(
      List<int> lengths, List<int> ayahs, int runeCount) {
    if (lengths.isEmpty || runeCount <= 0) return const <QcfLineAyah>[];
    final int chars = lengths.fold(0, (int a, int b) => a + b);
    final List<int> counts = <int>[
      for (final int len in lengths)
        chars == 0
            ? 1
            : (len * runeCount / chars).floor().clamp(1, runeCount),
    ];
    int total = counts.fold(0, (int a, int b) => a + b);
    int guard = 0;
    while (total != runeCount && guard++ < 100000) {
      int idx = 0;
      for (int i = 1; i < counts.length; i++) {
        if (counts[i] > counts[idx]) idx = i;
      }
      if (total < runeCount) {
        counts[idx]++;
        total++;
      } else {
        int pick = -1;
        for (int i = 0; i < counts.length; i++) {
          if (counts[i] > 1) {
            pick = i;
            break;
          }
        }
        if (pick < 0) break;
        counts[pick]--;
        total--;
      }
    }
    final List<QcfLineAyah> out = List<QcfLineAyah>.filled(counts.length, const QcfLineAyah(ayah: 0, start: 0, end: 0));
    int cursor = 0;
    for (int i = counts.length - 1; i >= 0; i--) {
      final int end = i == 0 ? runeCount - 1 : cursor + counts[i] - 1;
      out[i] = QcfLineAyah(ayah: ayahs[i], start: cursor, end: end);
      cursor = end + 1;
    }
    return out;
  }
}

/// أشكال الآيات على صفحة مرسومة من نص QCF.
///
/// مفيش ملف أشكال للصفحات المرسومة: الحدود بتتحسب وقت الرسم من نفس مواضع
/// الحروف اللي السطر بيرسمها، فالشكل بيطابق اللي العين شايفاه.
class QcfPageAyahs {
  QcfPageAyahs._();

  /// بيرجع شكل لكل آية على الصفحة، بإحداثيات نسبية لكتلة السطور (٠..١).
  ///
  /// الآية اللي بتكمل على أكتر من سطر ليها مستطيل لكل سطر، واللمس بيشتغل
  /// على أي واحد فيهم.
  ///
  /// لو عدد سطور التخطيط مش مطابق لعدد سطور النص المشفّر، بيرجع فاضي: شكل
  /// محسوب على سطور مزحلقة أسوأ من مفيش لمس، لأن الإصبع هيفتح آية غلط.
  static MushafPageShapes shapes({
    required int page,
    required List<MushafLine> layoutLines,
    required List<String> lines,
    required TextStyle style,
    required double measure,
    required double pitch,
    double maxGap = 40,
  }) {
    const MushafPageShapes none =
        MushafPageShapes(page: 0, ayahs: <MushafAyahShape>[]);
    // سطور الآيات بس: الترويسة والبسملة مش آيات ومش في النص المشفّر.
    final List<MushafLine> ayahLines = <MushafLine>[];
    final List<int?> surahs = <int?>[];
    int? surah;
    for (final MushafLine line in layoutLines) {
      if (line.isSurahName && line.surahNumber != null) {
        surah = line.surahNumber;
        continue;
      }
      if (line.type != 'ayah' || line.words.isEmpty) continue;
      ayahLines.add(line);
      surahs.add(surah);
    }
    if (ayahLines.isEmpty || ayahLines.length != lines.length) {
      return MushafPageShapes(page: page, ayahs: const <MushafAyahShape>[]);
    }
    final double height = pitch * lines.length;
    if (height <= 0 || measure <= 0) return none;

    final List<(List<(double, double)>, double)> laid = <(List<(double, double)>, double)>[
      for (final String text in lines)
        QcfJustifiedLine.layout(text, style, measure, maxGap: maxGap),
    ];
    final List<List<QcfLineAyah>> spans = QcfLineAyahs.spansForPage(
      lines: ayahLines,
      runeCounts: <int>[for (final (List<(double, double)>, double) l in laid) l.$1.length],
    );
    if (spans.isEmpty) {
      return MushafPageShapes(page: page, ayahs: const <MushafAyahShape>[]);
    }

    final List<MushafAyahShape> out = <MushafAyahShape>[];
    for (int i = 0; i < lines.length; i++) {
      final List<(double, double)> slots = laid[i].$1;
      if (slots.isEmpty) continue;
      for (final QcfLineAyah span in spans[i]) {
        double left = double.infinity;
        double right = 0;
        for (int k = span.start; k <= span.end && k < slots.length; k++) {
          final double l = measure - (slots[k].$1 + slots[k].$2);
          final double r = measure - slots[k].$1;
          if (l < left) left = l;
          if (r > right) right = r;
        }
        if (!left.isFinite || right <= left) continue;
        final Rect rect = Rect.fromLTRB(
          left / measure,
          i * pitch / height,
          right / measure,
          (i + 1) * pitch / height,
        );
        final int? lineSurah = surahs[i];
        final int at = out.indexWhere(
            (MushafAyahShape s) => s.ayah == span.ayah && s.surah == lineSurah);
        if (at >= 0) {
          out[at] = out[at].withLine(rect);
        } else {
          out.add(MushafAyahShape(
            ayah: span.ayah,
            surah: lineSurah,
            polygon: const <Offset>[],
            lines: <Rect>[rect],
          ));
        }
      }
    }
    return MushafPageShapes(page: page, ayahs: out);
  }
}
