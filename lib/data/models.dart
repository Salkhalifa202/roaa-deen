/// نماذج بيانات الأذكار.
///
/// الشكل مطابق لملف البيانات [assets/data/adhkar_sample.json]،
/// فأي ملف JSON بنفس الشكل يستبدل العينة بالكامل.
/// بعض عناصر الملف إرشادات (زي «قراءة آية الكرسي دبر كل صلاة») وليست نص
/// ذكر يُعدّ. الملف الحالي مبيديش نوع لكل عنصر، فالإرشادات معروفة بالمعرّف
/// هنا لحد ما الملف يحمل حقل "type": "guidance".
const Set<String> guidanceIds = <String>{'207'};

class Dhikr {
  const Dhikr({
    required this.id,
    required this.text,
    required this.repeat,
    this.source,
    this.reference,
    this.virtue,
    this.isGuidance = false,
    this.bookName,
  });

  final String id;
  final String text;
  final int repeat;
  final String? source;

  /// اسم الكتاب اللي الذكر جاي منه («حصن المسلم»)، بيتحدد من مستوى الملف.
  final String? bookName;

  /// مرجع الحديث كما في المصدر (مثال: «البخاري مع الفتح 11/ 113»).
  final String? reference;
  final String? virtue;

  /// السطر اللي بيتعرض للمستخدم تحت الذكر. بنعرض مرجع الحديث لو موجود،
  /// وإلا المصدر النصي — وعمرنا ما بنعرض وسوم المستودع الداخلية (repo:...)
  /// لأنها مش معلومة للمستخدم.
  String? get sourceLabel {
    final String? ref = reference?.trim();
    if (ref != null && ref.isNotEmpty) return ref;
    final String? src = source?.trim();
    if (src == null || src.isEmpty) return null;
    if (src.startsWith('repo:')) return null;
    return src;
  }

  /// العناصر الجاية من المستودع المفتوح — سطر مصدرها مرجع الحديث بتاعها زي ما هو.
  bool get fromOpenRepo => (source ?? '').startsWith('repo:');

  /// سطر المصدر اللي بيتعرض في القارئ وعلى كارت المشاركة.
  ///
  /// العناصر الـ85 بتاعة المستخدم مفيش في بياناتها اسم الكتاب، فبيتكتب
  /// لها سطر ثابت «حصن المسلم» (اختياريًا مع اسم القسم)، وبعده مرجع الحديث
  /// بتاعها لو موجود. العناصر الـ222 بتاعة المستودع بتفضل على مرجعها بس.
  String? get attribution {
    final String? ref = sourceLabel;
    final String book = (bookName ?? '').trim();
    if (fromOpenRepo || book.isEmpty) return ref;
    if (ref == null || ref.isEmpty) return book;
    return '$book · $ref';
  }

  /// إرشاد يُقرأ، مش ذكر يتعدّ — فمفيش له عدّاد.
  final bool isGuidance;

  factory Dhikr.fromJson(
    Map<String, dynamic> json, {
    String? fallbackId,
    String? bookName,
  }) {
    final rawRepeat = json['repeat'] ?? json['count'];
    final rawId = json['id'] ?? fallbackId ?? '';
    return Dhikr(
      id: rawId.toString(),
      text: (json['text'] ?? '').toString().trim(),
      repeat: rawRepeat is num
          ? rawRepeat.toInt()
          : (int.tryParse('$rawRepeat') ?? 1),
      // ملف المستخدم بيستخدم "reference"، والعينة القديمة كانت "source".
      source: json['source']?.toString(),
      reference: json['reference']?.toString(),
      virtue: json['virtue']?.toString(),
      isGuidance: json['type']?.toString() == 'guidance' ||
          guidanceIds.contains(rawId.toString()),
      bookName: bookName,
    );
  }
}

class DhikrCategory {
  const DhikrCategory({
    required this.id,
    required this.title,
    required this.items,
    this.subtitle,
    this.source,
  });

  final String id;
  final String title;
  final String? subtitle;

  /// مصدر القسم لو جاء من مستودع مفتوح (مش من ملف المستخدم).
  final String? source;
  final List<Dhikr> items;

  factory DhikrCategory.fromJson(Map<String, dynamic> json, {String? bookName}) {
    final rawItems = (json['items'] as List<dynamic>? ?? const []);
    final categoryId = (json['id'] ?? 'adhkar').toString();
    return DhikrCategory(
      id: categoryId,
      title: (json['title'] ?? '').toString(),
      subtitle: json['subtitle']?.toString(),
      source: json['source']?.toString(),
      items: <Dhikr>[
        for (var i = 0; i < rawItems.length; i++)
          Dhikr.fromJson(
            (rawItems[i] as Map).cast<String, dynamic>(),
            fallbackId: '${categoryId}_$i',
            bookName: bookName,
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
    final bookSource = json['source']?.toString();
    return AdhkarBook(
      version: (json['version'] as num?)?.toInt() ?? 1,
      note: json['note']?.toString(),
      source: bookSource,
      isSample: json['isSample'] as bool? ?? false,
      categories: <DhikrCategory>[
        for (final c in rawCategories)
          DhikrCategory.fromJson(
            (c as Map).cast<String, dynamic>(),
            bookName: bookSource,
          ),
      ],
    );
  }
}
