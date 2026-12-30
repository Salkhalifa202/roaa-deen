/// «أذكاري»: أذكار يكتبها المستخدم بنفسه.
///
/// دي أذكار شخصية: مالهاش فضل ولا مرجع، وبتتعرض في قسم منفصل ومكتوب عليها
/// صراحة إنها شخصية — عشان ما تتلخبطش مع الأذكار المأثورة في المكتبة.
library;

import 'dart:convert';

import '../../core/storage.dart';
import 'tasbih_dhikr_library.dart';

class MyDhikr {
  const MyDhikr({required this.id, required this.text, required this.count});

  final String id;
  final String text;
  final int count;

  Map<String, Object?> toJson() =>
      <String, Object?>{'id': id, 'text': text, 'count': count};

  static MyDhikr? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final Object? id = raw['id'];
    final Object? text = raw['text'];
    if (id is! String || text is! String || text.trim().isEmpty) return null;
    final Object? count = raw['count'];
    final int value = count is int ? count : 33;
    return MyDhikr(id: id, text: text, count: value > 0 ? value : 33);
  }

  /// الذكر بشكل تقدر شاشة المسبحة تشتغل بيه.
  TasbihDhikr toDhikr() => TasbihDhikr(
        id: 'my:$id',
        text: text,
        count: count,
        fadl: '',
        source: '',
        topic: '',
      );
}

class MyAdhkarStore {
  const MyAdhkarStore._();

  static const String key = 'tasbih.myAdhkar';

  static List<MyDhikr> load() {
    final String? raw = AppStorage.getString(key);
    if (raw == null || raw.isEmpty) return <MyDhikr>[];
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return <MyDhikr>[];
      return <MyDhikr>[
        for (final Object? item in decoded)
          if (MyDhikr.fromJson(item) case final MyDhikr dhikr) dhikr,
      ];
    } catch (_) {
      return <MyDhikr>[];
    }
  }

  static Future<void> save(List<MyDhikr> items) => AppStorage.setString(
        key,
        jsonEncode(<Map<String, Object?>>[
          for (final MyDhikr dhikr in items) dhikr.toJson(),
        ]),
      );

  static Future<void> add(String text, int count) async {
    final List<MyDhikr> items = load();
    items.insert(
      0,
      MyDhikr(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        text: text.trim(),
        count: count,
      ),
    );
    await save(items);
  }

  static Future<void> remove(String id) async {
    final List<MyDhikr> items = load()..removeWhere((MyDhikr d) => d.id == id);
    await save(items);
  }

  /// بيرجّع الذكر الشخصي بالمعرّف الكامل (`my:<id>`)، أو null.
  static TasbihDhikr? byFullId(String? fullId) {
    if (fullId == null || !fullId.startsWith('my:')) return null;
    final String id = fullId.substring(3);
    for (final MyDhikr dhikr in load()) {
      if (dhikr.id == id) return dhikr.toDhikr();
    }
    return null;
  }
}
