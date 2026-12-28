import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../core/storage.dart';
import 'models.dart';

/// تحميل الأذكار من ملف البيانات + حفظ عدّاد كل ذكر.
///
/// مصدر البيانات: assets/data/adhkar_sample.json
/// لاستبدال العينة بملف المستخدم الكامل: ضع الملف بنفس الاسم والشكل،
/// أو مرّر [assetPath] لمسار آخر.
class AdhkarRepository {
  AdhkarRepository({
    this.assetPath = 'assets/data/adhkar_sample.json',
    AssetBundle? bundle,
  }) : _bundle = bundle ?? rootBundle;

  final String assetPath;
  final AssetBundle _bundle;
  AdhkarBook? _book;

  AdhkarBook? get cached => _book;

  Future<AdhkarBook> load() async {
    if (_book != null) return _book!;
    final raw = await _bundle.loadString(assetPath);
    _book = AdhkarBook.fromJson(
      (jsonDecode(raw) as Map).cast<String, dynamic>(),
    );
    return _book!;
  }

  DhikrCategory? categoryById(String id) {
    final book = _book;
    if (book == null) return null;
    for (final category in book.categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  // ---- العدّاد اليومي لكل ذكر ----

  static String todayKey(DateTime now) =>
      '${now.year}-${now.month.toString().padLeft(2, '0')}-'
      '${now.day.toString().padLeft(2, '0')}';

  /// العدّاد يُصفّر تلقائيًا مع بداية يوم جديد.
  int countFor(String period, String dhikrId, DateTime now) =>
      AppStorage.getInt(K.dhikrCount(period, dhikrId, todayKey(now)));

  Future<int> increment(String period, String dhikrId, int max,
      DateTime now) async {
    final key = K.dhikrCount(period, dhikrId, todayKey(now));
    final next = (AppStorage.getInt(key) + 1).clamp(0, max);
    await AppStorage.setInt(key, next);
    return next;
  }

  Future<void> reset(String period, String dhikrId, DateTime now) async {
    await AppStorage.remove(K.dhikrCount(period, dhikrId, todayKey(now)));
  }

  int doneCount(DhikrCategory category, String period, DateTime now) {
    var done = 0;
    for (final dhikr in category.items) {
      if (countFor(period, dhikr.id, now) >= dhikr.repeat) done++;
    }
    return done;
  }
}
