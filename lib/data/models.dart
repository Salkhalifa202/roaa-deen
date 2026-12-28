/// نماذج بيانات الأذكار.
///
/// الشكل مطابق لملف البيانات [assets/data/adhkar_sample.json]،
/// فأي ملف JSON بنفس الشكل يستبدل العينة بالكامل.
class Dhikr {
  const Dhikr({
    required this.id,
    required this.text,
    required this.repeat,
    this.source,
    this.virtue,
  });

  final String id;
  final String text;
  final int repeat;
  final String? source;
  final String? virtue;

  factory Dhikr.fromJson(Map<String, dynamic> json, {String? fallbackId}) {
    final rawRepeat = json['repeat'] ?? json['count'];
    return Dhikr(
      id: (json['id'] ?? fallbackId ?? '').toString(),
      text: (json['text'] ?? '').toString().trim(),
      repeat: rawRepeat is num ? rawRepeat.toInt() : 1,
      source: json['source']?.toString(),
      virtue: json['virtue']?.toString(),
    );
  }
}

class DhikrCategory {
  const DhikrCategory({
    required this.id,
    required this.title,
    required this.items,
    this.subtitle,
  });

  final String id;
  final String title;
  final String? subtitle;
  final List<Dhikr> items;

  factory DhikrCategory.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List<dynamic>? ?? const []);
    final categoryId = (json['id'] ?? 'adhkar').toString();
    return DhikrCategory(
      id: categoryId,
      title: (json['title'] ?? '').toString(),
      subtitle: json['subtitle']?.toString(),
      items: <Dhikr>[
        for (var i = 0; i < rawItems.length; i++)
          Dhikr.fromJson(
            (rawItems[i] as Map).cast<String, dynamic>(),
            fallbackId: '${categoryId}_$i',
          ),
      ],
    );
  }
}

class AdhkarBook {
  const AdhkarBook({
    required this.categories,
    this.version = 1,
    this.note,
    this.isSample = true,
  });

  final int version;
  final String? note;
  final bool isSample;
  final List<DhikrCategory> categories;

  factory AdhkarBook.fromJson(Map<String, dynamic> json) {
    final rawCategories = (json['categories'] as List<dynamic>? ?? const []);
    return AdhkarBook(
      version: (json['version'] as num?)?.toInt() ?? 1,
      note: json['note']?.toString(),
      isSample: json['isSample'] as bool? ?? true,
      categories: <DhikrCategory>[
        for (final c in rawCategories)
          DhikrCategory.fromJson((c as Map).cast<String, dynamic>()),
      ],
    );
  }
}
