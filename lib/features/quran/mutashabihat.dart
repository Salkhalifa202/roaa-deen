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
/// البيانات إحداثيات ومصادر بس — **مفيش نص قرآن هنا**، وكل آية بتتعرض من
/// نصنا احنا. المصدر المفتوح: ahmadjz/quran-mutashabihat (CC0)، وتحفّظه
/// محفوظ زي ما هو: إحداثيات مراجَعة، مش تأييد علمي، وليست شاملة.
class Mutashabihat {
  Mutashabihat._(this._entries, this._byAyah);

  static const String asset = 'assets/quran/mutashabihat.json';

  /// تحفّظ المجموعة نفسه، بيتعرض صغير في الشاشة.
  static const String caveat = 'إحداثيات مراجَعة، ليست تأييدًا علميًا، وغير شاملة';

  final List<MutashabihatEntry> _entries;
  final Map<String, List<int>> _byAyah;

  static Mutashabihat? _cached;

  static Future<Mutashabihat> load({AssetBundle? bundle}) async {
    final Mutashabihat? cached = _cached;
    if (cached != null) return cached;
    final String raw = await (bundle ?? rootBundle).loadString(asset);
    final Map<String, dynamic> json =
        (jsonDecode(raw) as Map).cast<String, dynamic>();
    final List<dynamic> rawEntries =
        (json['entries'] as List<dynamic>?) ?? <dynamic>[];
    final List<MutashabihatEntry> entries = <MutashabihatEntry>[];
    final Map<String, List<int>> byAyah = <String, List<int>>{};
    for (final dynamic raw in rawEntries) {
      if (raw is! Map) continue;
      final Map<String, dynamic> e = raw.cast<String, dynamic>();
      final Map<String, String> sources = <String, String>{};
      final Map<String, dynamic> rawSources =
          (e['sources'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};
      rawSources.forEach((String key, dynamic value) {
        final Map<String, dynamic> v = (value as Map).cast<String, dynamic>();
        final String ref = (v['ref'] as String?) ?? '';
        final String pages = (v['pages'] as String?) ?? '';
        if (ref.isEmpty) return;
        sources[key] = pages.isEmpty ? ref : '$ref|$pages';
      });
      final List<MutashabihatMember> members = <MutashabihatMember>[];
      for (final dynamic mRaw in (e['members'] as List<dynamic>?) ?? <dynamic>[]) {
        if (mRaw is! Map) continue;
        final Map<String, dynamic> m = mRaw.cast<String, dynamic>();
        final List<int> diff = <int>[];
        for (final dynamic d in (m['diff'] as List<dynamic>?) ?? <dynamic>[]) {
          if (d is List && d.isNotEmpty) {
            final int start = (d.first as num).toInt();
            final int end = d.length > 1 ? (d.last as num).toInt() : start;
            for (int i = start; i <= end; i++) {
              diff.add(i);
            }
          }
        }
        members.add(MutashabihatMember(
          ayah: (m['ayah'] as String?) ?? '',
          diff: diff,
          sources: ((m['sources'] as List<dynamic>?) ?? <dynamic>[])
              .whereType<String>()
              .toList(),
        ));
      }
      if (members.isEmpty) continue;
      final int index = entries.length;
      entries.add(MutashabihatEntry(
        id: (e['id'] as String?) ?? '',
        note: (e['note'] as String?) ?? '',
        members: members,
        sources: sources,
      ));
      for (final MutashabihatMember m in members) {
        byAyah.putIfAbsent(m.ayah, () => <int>[]).add(index);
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
}
