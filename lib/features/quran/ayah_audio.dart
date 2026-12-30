import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// صوت الآيات: مصدر Quran.com اللي بيرجّع ملف mp3 لكل آية.
///
/// التلاوات اللي عندنا على MP3Quran ملفات سورة كاملة، فمفيش حدود آيات.
/// المصدر ده هو اللي بيمكّن نطاقات الاستماع (آية/صفحة/سورة/جزء/مخصص)
/// والتكرار في المشغّل.
///
/// الربط بالقارئ مش تخمين: `docs/data/quran-ayah-audio.json` فيه ٨ تلاوات
/// اتأكد تطابقها (القارئ + نوع التلاوة)، والباقي مقصود إنه مش مربوط.
class AyahAudio {
  AyahAudio._();

  static const String _api = 'https://api.quran.com/api/v4';

  /// معرّفات Quran.com للتلاوات اللي اتأكد تطابقها مع تلاوات التطبيق.
  static const Map<String, int> recitationIds = <String, int>{
    'muhammad-minshawi/r1': 9,
    'muhammad-minshawi/r2': 8,
    'mahmoud-husary/r1': 6,
    'mahmoud-husary/r6': 12,
    'abdulbasit-abdulsamad/r1': 1,
    'abdulbasit-abdulsamad/r2': 2,
    'mishary-alafasy/r1': 7,
    'abdulrahman-sudais/r1': 3,
  };

  /// هل التلاوة دي ليها صوت آية-آية؟ لو لأ، الاستماع بيفضل على مستوى السورة.
  static bool supports(String recitationCode) =>
      recitationIds.containsKey(recitationCode);

  static int? idFor(String recitationCode) => recitationIds[recitationCode];

  static final Map<String, List<String>> _memory = <String, List<String>>{};

  /// روابط آيات سورة كاملة للتلاوة دي، مرتّبة برقم الآية (index ٠ = آية ١).
  ///
  /// بيتقرأ من كاش الذاكرة، وبعده من كاش على القرص، وبعده من الـAPI مرة
  /// واحدة لكل سورة. الـAPI بيرجّع المسار نسبي أو `//host/...`، وبنحوّله
  /// لرابط كامل في [resolveUrl].
  static Future<List<String>?> urlsFor(
    String recitationCode,
    int surah, {
    HttpClient? client,
  }) async {
    final int? id = idFor(recitationCode);
    if (id == null) return null;
    final String key = '$recitationCode#$surah';
    final List<String>? cached = _memory[key];
    if (cached != null) return cached;

    final File file = await _cacheFile(key);
    if (await file.exists()) {
      try {
        final List<dynamic> raw =
            jsonDecode(await file.readAsString()) as List<dynamic>;
        final List<String> urls =
            raw.map((dynamic e) => resolveUrl(e as String)).toList();
        _memory[key] = urls;
        return urls;
      } catch (_) {
        // كاش بايظ: بنمسحه ونكمّل من الشبكة.
        try {
          await file.delete();
        } catch (_) {}
      }
    }

    final HttpClient http = client ?? HttpClient();
    try {
      final Uri uri = Uri.parse(
        '$_api/recitations/$id/by_chapter/$surah?per_page=300',
      );
      final HttpClientRequest req = await http.getUrl(uri);
      final HttpClientResponse res = await req.close();
      if (res.statusCode != 200) return null;
      final String body = await res.transform(utf8.decoder).join();
      final Map<String, dynamic> json =
          jsonDecode(body) as Map<String, dynamic>;
      final List<dynamic> files = json['audio_files'] as List<dynamic>? ?? const <dynamic>[];
      if (files.isEmpty) return null;
      final List<String> rel = files
          .map((dynamic e) => (e as Map<String, dynamic>)['url'] as String)
          .toList();
      final List<String> urls = rel.map(resolveUrl).toList();
      _memory[key] = urls;
      try {
        await file.writeAsString(jsonEncode(rel));
      } catch (_) {
        // الكاش على القرص رفاهية؛ الفشل فيه مش فشل في التشغيل.
      }
      return urls;
    } catch (_) {
      return null;
    } finally {
      if (client == null) http.close();
    }
  }

  /// المسار اللي بيرجّعه الـAPI إما نسبي على `verses.quran.com` أو
  /// بروتوكول-نسبي على مرآة everyayah.
  static String resolveUrl(String raw) {
    if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;
    if (raw.startsWith('//')) return 'https:$raw';
    return 'https://verses.quran.com/$raw';
  }

  static Future<File> _cacheFile(String key) async {
    final Directory dir = await getApplicationSupportDirectory();
    final Directory sub = Directory('${dir.path}/ayah_audio');
    if (!await sub.exists()) await sub.create(recursive: true);
    return File('${sub.path}/${key.replaceAll('/', '_').replaceAll('#', '_')}.json');
  }

  /// مسح كاش الذاكرة (للاختبارات).
  static void clearMemoryCache() => _memory.clear();
}

/// نطاق استماع داخل سورة واحدة: من آية لآية.
///
/// الأنواع اللي التطبيق بيعرضها كلها بتتحوّل لنطاق واحد أو أكتر من دول،
/// والحساب هنا نقي ومختبَر بدل ما يكون جوه الواجهة.
class AyahRange {
  const AyahRange({required this.surah, required this.from, required this.to});

  final int surah;
  final int from;
  final int to;

  bool get isValid => from >= 1 && to >= from;

  int get count => to - from + 1;

  /// أرقام الآيات بالترتيب (١-based) زي ما بتتفهرس في قائمة الروابط.
  List<int> get ayahs => <int>[for (int a = from; a <= to; a++) a];

  /// ياخد جزء من النطاق: `skip` آية من الأول و`take` آية بعده.
  AyahRange slice(int skip, int take) {
    final int start = from + skip;
    final int end = (start + take - 1).clamp(start, to);
    return AyahRange(surah: surah, from: start, to: end);
  }

  @override
  String toString() => 'AyahRange($surah:$from-$to)';
}

/// قائمة تشغيل جاهزة للمشغّل: روابط وأرقام آيات بنفس الترتيب.
class AyahQueue {
  const AyahQueue({required this.urls, required this.ayahs});

  final List<String> urls;
  final List<int> ayahs;

  bool get isEmpty => urls.isEmpty;
}

/// يبني قائمة التشغيل لنطاق: [repeat] تكرار للنطاق كله (١ = مرة واحدة).
///
/// التكرار هنا بيتبني بتكرار الآيات في القائمة نفسها، فالمشغّل مش محتاج
/// يعرف حاجة عن التكرار — بيمشي على القائمة وخلاص.
AyahQueue buildAyahQueue({
  required AyahRange range,
  required List<String> urls,
  int repeat = 1,
}) {
  final List<String> queue = <String>[];
  final List<int> ayahs = <int>[];
  final int times = repeat < 1 ? 1 : repeat;
  for (int r = 0; r < times; r++) {
    for (final int ayah in range.ayahs) {
      final int index = ayah - 1;
      if (index < 0 || index >= urls.length) continue;
      queue.add(urls[index]);
      ayahs.add(ayah);
    }
  }
  return AyahQueue(urls: queue, ayahs: ayahs);
}

/// يبني نطاق «من آية لآخر السورة».
AyahRange rangeToEnd(int surah, int from, int lastAyah) =>
    AyahRange(surah: surah, from: from, to: lastAyah);

/// يبني نطاق سورة كاملة.
AyahRange fullSurah(int surah, int lastAyah) =>
    AyahRange(surah: surah, from: 1, to: lastAyah);
