import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/storage.dart';

/// نسخ احتياطي واسترجاع: ملف JSON صغير فيه خطط الختمة، وسجل العبادات،
/// وآخر مواضع القراءة، والعدادات، والإعدادات.
///
/// التصدير بيتبعت كملف من قائمة المشاركة، والاسترجاع بياخد نفس النص
/// ويرجّع المفاتيح زي ما كانت.
class Backup {
  const Backup._();

  /// البادئات اللي بتتدخل في النسخة. الموقع مش منها: بيتبني من جديد على
  /// أي جهاز تاني، ومش عايزين نسخة قديمة تزرع إحداثيات غلط.
  static const List<String> prefixes = <String>[
    'khatma.',
    'worship.',
    'quran.',
    'tasbih.',
    'settings.',
    'adhkar.',
  ];

  static Map<String, Object?> collect() {
    final Map<String, Object?> out = <String, Object?>{};
    for (final String key in AppStorage.prefs.getKeys()) {
      if (!prefixes.any(key.startsWith)) continue;
      final Object? value = AppStorage.prefs.get(key);
      if (value is String || value is int || value is bool || value is double) {
        out[key] = value;
      }
    }
    return out;
  }

  static String encode() => const JsonEncoder.withIndent('  ').convert(
        <String, Object?>{
          'app': 'roaa',
          'version': 1,
          'exported_at': DateTime.now().toIso8601String(),
          'values': collect(),
        },
      );

  static Future<void> share() async {
    final Directory dir = await getTemporaryDirectory();
    final File file = File('${dir.path}/roaa-backup.json');
    await file.writeAsString(encode());
    await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[XFile(file.path)],
        text: 'نسخة احتياطية من رُؤى',
      ),
    );
  }

  /// بيرجّع عدد المفاتيح اللي اترجعت، أو -1 لو النص مش نسخة صالحة.
  static Future<int> restore(String raw) async {
    Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return -1;
    }
    if (decoded is! Map) return -1;
    final Object? values = decoded['values'];
    if (values is! Map) return -1;
    int count = 0;
    for (final MapEntry<Object?, Object?> entry in values.entries) {
      final Object? key = entry.key;
      final Object? value = entry.value;
      if (key is! String) continue;
      if (!prefixes.any(key.startsWith)) continue;
      if (value is String) {
        await AppStorage.setString(key, value);
      } else if (value is int) {
        await AppStorage.setInt(key, value);
      } else if (value is bool) {
        await AppStorage.setBool(key, value);
      } else if (value is double) {
        await AppStorage.setDouble(key, value);
      } else {
        continue;
      }
      count++;
    }
    return count;
  }
}
