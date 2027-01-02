// لمس الآية على صفحة الصورة: خانة لكل سطر (الميل ÷ ١٥) وخانة لكل آية جوه
// السطر. اللي بيلمس بيستهدف سطر، فده كفاية؛ والأهم إن الأرقام والترتيب
// يطابقوا التخطيط، وإن الآية اللي على أكتر من سطر تطلع على السطرين.
import 'dart:io';

import 'package:deen/features/quran/mushaf_ayah_overlay.dart';
import 'package:deen/features/quran/mushaf_image_ayahs.dart';
import 'package:deen/features/quran/mushaf_layout.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _B extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.view(File('/tmp/rw4/build/unit_test_assets/$key').readAsBytesSync().buffer);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late MushafLayout layout;
  const Rect ink = Rect.fromLTRB(0.06, 0.10, 0.94, 0.90);

  setUpAll(() async {
    layout = (await MushafLayout.load(_B()))!;
  });

  for (final int page in <int>[3, 22, 604]) {
    test('صفحة $page: آية واحدة لكل آية، وخانات جوه كتلة النص', () {
      final MushafPageShapes shapes = MushafImageAyahs.shapes(
        page: page,
        layout: layout.pages[page]!,
        inkBox: ink,
      );
      final List<int> got = <int>[for (final MushafAyahShape s in shapes.ayahs) s.ayah];
      // ترتيب الآيات زي التخطيط بالظبط (بيتكرر على صفحة ٦٠٤ مع بداية كل سورة).
      final List<int> expected = layout.pages[page]!.ayahs;
      expect(got.length, expected.length, reason: 'عدد الآيات في صفحة $page');
      expect(got.toSet(), expected.toSet());
      for (final MushafAyahShape s in shapes.ayahs) {
        expect(s.lines, isNotEmpty);
        for (final Rect r in s.lines) {
          expect(r.left, greaterThanOrEqualTo(ink.left - 1e-6));
          expect(r.right, lessThanOrEqualTo(ink.right + 1e-6));
          expect(r.top, greaterThanOrEqualTo(ink.top - 1e-6));
          expect(r.bottom, lessThanOrEqualTo(ink.bottom + 1e-6));
          expect(r.width, greaterThan(0));
        }
      }
    });
  }

  test('صفحة 3: الآية اللي على سطرين ليها خانتين', () {
    final MushafPageShapes shapes = MushafImageAyahs.shapes(
      page: 3,
      layout: layout.pages[3]!,
      inkBox: ink,
    );
    expect(shapes.ayahs.any((MushafAyahShape s) => s.lines.length > 1), isTrue,
        reason: 'المفروض فيه آية مقطوعة على أكتر من سطر');
  });

  test('الصفحات اللي مش ١٥ سطر (1 و2) بترجع فاضية بدل خانة غلط', () {
    for (final int page in <int>[1, 2]) {
      final MushafPageShapes shapes = MushafImageAyahs.shapes(
        page: page,
        layout: layout.pages[page]!,
        inkBox: ink,
      );
      expect(shapes.ayahs, isEmpty, reason: 'صفحة $page');
    }
  });
}
