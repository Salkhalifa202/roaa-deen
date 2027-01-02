import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

/// عضو واحد في إدخال متشابهات: آية، وأين تختلف كلماتها.
class MutashabihatMember {
  const MutashabihatMember({
    required this.ayah,
    required this.diff,
    required this.sources,
  });

  /// «٢:٢٦» بأرقام لاتينية في البيانات، وبتتحوّل للعرض.
  final String ayah;

  /// أرقام الكلمات اللي المصادر نصّت على اختلافها (١ = أول كلمة).
  final List<int> diff;

  final List<String> sources;

  int get surah => int.parse(ayah.split(':').first);
  int get number => int.parse(ayah.split(':').last);
}

/// إدخال متشابهات واحد: آيتان أو أكتر بتتشابه، ومصادر الحكم.
class MutashabihatEntry {
  const MutashabihatEntry({
    required this.id,
    required this.note,
    required this.members,
    required this.sources,
  });

  final String id;
  final String note;
  final List<MutashabihatMember> members;

  /// معرّف المصدر → «الكتاب|الصفحات» (المؤلف والعنوان والصفحة، وبس).
  final Map<String, String> sources;
}

/// فهرس المتشابهات: من الآية لِلإدخالات اللي فيها.
///
/// البيانات **من مجموعة منشورة** (`Quran_Mutashabihat_Data`، CC0): كل إدخال
/// آية وأخواتها المتشابهة معها. مفيش نص قرآن هنا — كل آية بتتعرض من نصنا
/// احنا، والمصدر بيدي التجميع بس.
///
/// التجميع آلي ومبني على تشابه الألفاظ، مش قائمة عالم بأوجه الوقف والابتداء.
/// الشاشة بتقول ده للقارئ، لأن مصحف بيقول «متشابهات» من غير ما يقول مصدرها
/// بيسيب القارئ يفترض إن وراها لجنة.
class Mutashabihat {
  Mutashabihat._(this._entries, this._byAyah);

  static const String asset = 'assets/quran/mutashabihat_waqar.json';

  /// السطر اللي بيتعرض صغير تحت القائمة.
  static const String caveat =
      'المصدر: Quran_Mutashabihat_Data (CC0) — تجميع آلي لتشابه الألفاظ، وليست قائمة عالم.';

  /// وصف المصدر اللي بيتعرض فوق القائمة.
  static const String sourceLabel = 'متشابهات منشورة (CC0)';
  static const String sourceUrl =
      'https://github.com/Waqar144/Quran_Mutashabihat_Data';

  final List<MutashabihatEntry> _entries;
  final Map<String, List<int>> _byAyah;

  static Mutashabihat? _cached;

  static Future<Mutashabihat> load({AssetBundle? bundle}) async {
    final Mutashabihat? cached = _cached;
    if (cached != null) return cached;
    final String raw = await (bundle ?? rootBundle).loadString(asset);
    final Map<String, dynamic> json =
        (jsonDecode(raw) as Map).cast<String, dynamic>();
    final List<dynamic> groups = (json['groups'] as List<dynamic>?) ?? <dynamic>[];
    final List<MutashabihatEntry> entries = <MutashabihatEntry>[];
    final Map<String, List<int>> byAyah = <String, List<int>>{};
    // المجموعة المنشورة فيها الطرفين: (٢:٢٦ ← ١٣:٢٤) و(١٣:٢٤ ← ٢:٢٦).
    // من غير الدمج ده القارئ بيشوف نفس الزوج مرتين.
    final Set<String> seen = <String>{};
    for (final dynamic rawGroup in groups) {
      if (rawGroup is! Map) continue;
      final Map<String, dynamic> g = rawGroup.cast<String, dynamic>();
      final List<String> sources = <String>[
        for (final dynamic a in (g['source'] as List<dynamic>?) ?? <dynamic>[])
          if (a is String && a.contains(':')) a,
      ];
      final List<String> matches = <String>[
        for (final dynamic list in (g['matches'] as List<dynamic>?) ?? <dynamic>[])
          if (list is List)
            for (final dynamic a in list)
              if (a is String && a.contains(':')) a,
      ];
      if (sources.isEmpty || matches.isEmpty) continue;
      final String signature = (<String>{...sources, ...matches}.toList()..sort()).join(',');
      if (!seen.add(signature)) continue;
      final List<MutashabihatMember> members = <MutashabihatMember>[
        for (final String a in <String>[...sources, ...matches])
          MutashabihatMember(ayah: a, diff: const <int>[], sources: const <String>[]),
      ];
      final int index = entries.length;
      entries.add(MutashabihatEntry(
        id: 'g$index',
        // «السياق متشابه» من المصدر نفسه: التشابه في السياق مش في اللفظ.
        note: g['context'] == true ? 'تشابه السياق' : '',
        members: members,
        sources: const <String, String>{},
      ));
      for (final String a in <String>{...sources, ...matches}) {
        byAyah.putIfAbsent(a, () => <int>[]).add(index);
      }
    }
    return _cached = Mutashabihat._(entries, byAyah);
  }

  /// الإدخالات اللي فيها الآية دي — ده اللي الشاشة بتفتح عليه.
  List<MutashabihatEntry> forAyah(String ayahKey) {
    final List<int>? ids = _byAyah[ayahKey];
    if (ids == null) return const <MutashabihatEntry>[];
    return <MutashabihatEntry>[for (final int i in ids) _entries[i]];
  }

  int get entryCount => _entries.length;

  /// عدد الآيات اللي ليها متشابهات.
  int get ayahCount => _byAyah.length;
}
