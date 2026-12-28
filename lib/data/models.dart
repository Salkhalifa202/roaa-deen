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
    final rawId = json['id'] ?? fallbackId ?? '';
    return Dhikr(
      id: rawId.toString(),
      text: (json['text'] ?? '').toString().trim(),
      repeat: rawRepeat is num
          ? rawRepeat.toInt()
          : (int.tryParse('$rawRepeat') ?? 1),
      // ملف المستخدم بيستخدم "reference"، والعينة القديمة كانت "source".
      source: (json['source'] ?? json['reference'])?.toString(),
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
    this.source,
    this.isSample = false,
  });

  final int version;
  final String? note;

  /// اسم الكتاب اللي جاءت منه النصوص، مثل «حصن المسلم».
  final String? source;
  final bool isSample;
  final List<DhikrCategory> categories;

  factory AdhkarBook.fromJson(Map<String, dynamic> json) {
    final rawCategories = (json['categories'] as List<dynamic>? ?? const []);
    return AdhkarBook(
      version: (json['version'] as num?)?.toInt() ?? 1,
      note: json['note']?.toString(),
      source: json['source']?.toString(),
      isSample: json['isSample'] as bool? ?? false,
      categories: <DhikrCategory>[
        for (final c in rawCategories)
          DhikrCategory.fromJson((c as Map).cast<String, dynamic>()),
      ],
    );
  }
}
