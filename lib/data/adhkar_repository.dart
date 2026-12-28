import 'dart:convert';

import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../core/storage.dart';
import 'models.dart';

/// تحميل الأذكار من ملف البيانات + عدّاد كل ذكر + المفضلة.
///
/// مصدر البيانات: assets/data/adhkar.json — ملف المستخدم كما وصل:
/// { source, categories: [ { id, title, subtitle, items: [ { id, text,
///   count, reference } ] } ] }.
class AdhkarRepository {
  AdhkarRepository({
    this.assetPath = 'assets/data/adhkar.json',
    AssetBundle? bundle,
  }) : _bundle = bundle ?? rootBundle;

  final String assetPath;
  final AssetBundle _bundle;
  AdhkarBook? _book;

  /// المفضلة، مشتركة بين الشاشات.
  static final Favourites favourites = Favourites();

  AdhkarBook? get cached => _book;

  Future<AdhkarBook> load() async {
    if (_book != null) return _book!;
    final raw = await _bundle.loadString(assetPath);
    _book = AdhkarBook.fromJson(
      (jsonDecode(raw) as Map).cast<String, dynamic>(),
    );
    favourites.load();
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

/// المفضلة: مجموعة معرّفات محفوظة في التخزين، وبتنبّه الشاشات لما تتغير.
class Favourites extends ChangeNotifier {
  final Set<String> _ids = <String>{};

  void load() {
    _ids
      ..clear()
      ..addAll(AppStorage.prefs.getStringList(K.favourites) ?? const <String>[]);
    notifyListeners();
  }

  bool contains(String id) => _ids.contains(id);

  int get length => _ids.length;

  Set<String> get ids => Set<String>.unmodifiable(_ids);

  Future<void> toggle(String id) async {
    if (!_ids.remove(id)) _ids.add(id);
    await AppStorage.prefs.setStringList(K.favourites, _ids.toList());
    notifyListeners();
  }
}
