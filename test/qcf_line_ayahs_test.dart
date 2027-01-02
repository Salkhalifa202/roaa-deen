// ربط حروف السطر بالآيات.
//
// الاختبارات دي بتحمي حاجتين: كل آية بتاخد حروفها مرة واحدة بالظبط (مفيش
// فراغ ولا تراكب)، والآية اللي بتكمل على السطر اللي بعده بتطلع على السطرين
// بنفس الرقم. الحالة التانية هي اللي بتفشل لو التقسيم بيشتغل على السطر
// لوحده، ووقتها اللمس بيفتح آية غلط على أي صفحة فيها آية طويلة.
import 'dart:io';

import 'package:deen/features/quran/mushaf_layout.dart';
import 'package:deen/features/quran/qcf_line_ayahs.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _FileBundle extends CachingAssetBundle {
  _FileBundle(this.root);

  final String root;

  @override
  Future<ByteData> load(String key) async {
    final File file = File('$root/$key');
    if (!file.existsSync()) throw StateError('asset not found: $key');
    return ByteData.view(file.readAsBytesSync().buffer);
  }
}

/// سطور الآيات في التخطيط: الترويسة والبسملة مش آيات.
List<MushafLine> _ayahLines(MushafPage page) => <MushafLine>[
      for (final MushafLine l in page.lines)
        if (l.type == 'ayah' && l.words.isNotEmpty) l,
    ];

/// عدد حروف السطر من التخطيط نفسه (نص الكلمات مجموع).
int _layoutRunes(MushafLine line) {
  int n = 0;
  for (final MushafWord w in line.words) {
    n += w.text.runes.length;
  }
  return n;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MushafLayout layout;
  setUpAll(() async {
    final MushafLayout? l =
        await MushafLayout.load(_FileBundle('build/unit_test_assets'));
    expect(l, isNotNull, reason: 'تخطيط المصحف لازم يتحمّل');
    layout = l!;
  });

  for (final int page in <int>[1, 2, 3, 22, 604]) {
    test('صفحة $page: كل آية لها حروفها مرة واحدة', () {
      final MushafPage mp = layout.pages[page]!;
      final List<MushafLine> lines = _ayahLines(mp);
      final List<int> runes = <int>[for (final MushafLine l in lines) _layoutRunes(l)];
      final List<List<QcfLineAyah>> perLine = QcfLineAyahs.spansForPage(
        lines: lines,
        runeCounts: runes,
      );
      expect(perLine.length, lines.length, reason: 'صفحة $page ما اتقسمتش');
      final List<int> seen = <int>[];
      for (int i = 0; i < lines.length; i++) {
        final List<QcfLineAyah> spans = perLine[i];
        expect(spans, isNotEmpty, reason: 'سطر آية من غير تقسيم في صفحة $page');
        // المجموعات بترتيب القراءة، لكن حروفها بترتيب الرسم: أول آية على
        // السطر بتاخد أعلى الفهارس (ناحية اليمين).
        expect(spans.first.end, runes[i] - 1);
        expect(spans.last.start, 0);
        for (int s = 1; s < spans.length; s++) {
          expect(spans[s].end, spans[s - 1].start - 1,
              reason: 'فراغ أو تراكب في صفحة $page');
        }
        for (final QcfLineAyah sp in spans) {
          expect(sp.end, greaterThanOrEqualTo(sp.start));
          if (seen.isEmpty || seen.last != sp.ayah) seen.add(sp.ayah);
        }
      }
      // ترتيب الآيات اللي طلع لازم يكون هو نفسه ترتيب التخطيط بالظبط.
      // (مش تصاعدي: صفحة ٦٠٤ فيها ٣ سور، فالأرقام بتبدأ من ١ تاني.)
      expect(seen, mp.ayahs, reason: 'ترتيب الآيات في صفحة $page');
    });
  }

  test('آية بتكمل على سطرين: نفس الرقم على السطرين', () {
    final MushafPage mp = layout.pages[3]!;
    final List<MushafLine> lines = _ayahLines(mp);
    final List<List<QcfLineAyah>> perLine = QcfLineAyahs.spansForPage(
      lines: lines,
      runeCounts: <int>[for (final MushafLine l in lines) _layoutRunes(l)],
    );
    int spanning = 0;
    for (int i = 0; i + 1 < perLine.length; i++) {
      if (perLine[i].isEmpty || perLine[i + 1].isEmpty) continue;
      if (perLine[i].last.ayah == perLine[i + 1].first.ayah) {
        spanning++;
        // السطر الأول بيسيب الجزء بتاعه في آخر السطر (شمال)، واللي بعده
        // بيكمّل من أول السطر (يمين).
        expect(perLine[i].last.start, 0);
        expect(perLine[i + 1].first.end, _layoutRunes(lines[i + 1]) - 1);
      }
    }
    expect(spanning, greaterThan(0),
        reason: 'صفحة 3 فيها آية مقطوعة على سطرين، ولازم الاختبار يشوفها');
  });
}
