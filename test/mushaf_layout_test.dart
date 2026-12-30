import 'dart:convert';

import 'package:deen/features/quran/mushaf_layout.dart';
import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// حزمة أصول مزيّفة: بترجّع نص JSON بدل ملف حقيقي.
class _FakeBundle extends CachingAssetBundle {
  _FakeBundle(this.contents);

  final Map<String, String> contents;

  @override
  Future<ByteData> load(String key) async {
    final String? body = contents[key];
    if (body == null) throw FlutterError('missing $key');
    final List<int> bytes = utf8.encode(body);
    return ByteData.view(Uint8List.fromList(bytes).buffer);
  }
}

void main() {
  test('قراءة تخطيط صفحة بسطرين وكلمتين', () async {
    final String json = jsonEncode(<String, Object>{
      'source': 'اختبار',
      'licence': 'CC BY 4.0',
      'lines_per_page': 15,
      'pages': <Object>[
        <String, Object>{
          'p': 1,
          'l': <Object>[
            <String, Object>{'c': 1, 'w': <Object>[]},
            <Object>['الْحَمْدُ', <Object>['لِلَّهِ', 2]],
          ],
        },
      ],
    });
    final MushafLayout? layout = await MushafLayout.load(
      _FakeBundle(<String, String>{MushafLayout.assetPath: json}),
    );
    expect(layout, isNotNull);
    expect(layout!.linesPerPage, 15);
    expect(layout.pages.keys, <int>[1]);
    final MushafPage page = layout.pages[1]!;
    expect(page.lines.length, 2);
    expect(page.lines.first.centered, isTrue);
    expect(page.lines.last.words.first.text, 'الْحَمْدُ');
    expect(page.lines.last.words.last.ayah, 2);
    expect(page.ayahs, <int>[2]);
  });

  test('ملف مش موجود بيرجّع null بدل ما يوقع', () async {
    final MushafLayout? layout = await MushafLayout.load(
      _FakeBundle(<String, String>{}),
    );
    expect(layout, isNull);
  });

  test('صفحة برقم بره المدى بتتجاهل', () async {
    final String json = jsonEncode(<String, Object>{
      'pages': <Object>[
        <String, Object>{
          'p': 900,
          'l': <Object>[
            <Object>['نص'],
          ],
        },
      ],
    });
    final MushafLayout? layout = await MushafLayout.load(
      _FakeBundle(<String, String>{MushafLayout.assetPath: json}),
    );
    expect(layout, isNull);
  });
}
