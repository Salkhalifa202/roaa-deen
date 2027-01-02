import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// صفحات مصحف التجويد: ٦٠٤ صورة، **بتتنزّل عند الطلب** مش مضمّنة في
/// التطبيق. السبب مقاس: تضمينها كان بيخلي الـAPK ٢١٢ ميجا، وده مش بينشر
/// على المتجر ومش بينزل على موبايل بباقة محدودة.
///
/// التطبيق بيضمّن ٦ صفحات بس (عيّنة) عشان أي شاشة تفضل شغالة من غير نت،
/// والباقي بيتنزّل من مستودع roaa-audio بفهرس فيه بصمة SHA-256 لكل صفحة.
class MushafPageStore {
  const MushafPageStore._();

  /// الصفحات المضمّنة في التطبيق (عيّنة صغيرة).
  static const Set<int> samplePages = <int>{1, 2, 3, 293, 350, 355, 604};

  /// فهرس الإصدار الجديد: مصحف المدينة بالتجويد (KFGQPC V4، ٦٠٤ صفحة،
  /// ورقة ١٠٨٠×٢١٦٠ لكل الصفحات) مع بصمة SHA-256 لكل صفحة.
  static const String indexUrl =
      'https://raw.githubusercontent.com/Salkhalifa202/roaa-audio/main/pages/index-v2.json';

  /// بصمة فهرس الصفحات الملوّنة مثبّتة في التطبيق.
  ///
  /// الفهرس هو اللي بيحدد روابط الصور وبصماتها، وهو نفسه بيتحمّل من نفس
  /// المسار غير الموثّق. من غير التثبيت ده، أي حد يقدر يكتب في المستودع
  /// بيقرر أي صفحات قرآن كل المستخدمين ينزّلوها. لو الفهرس اتغيّر لازم
  /// يتغيّر الرقم ده في كوميت مقصود.
  static const String indexV2Sha256 =
      'bc1fc848a1e5fc37c0c0597cd16676bd860ec4b9d0a317084f401512cd47d180';

  /// مكان الصور نفسه: مستودع CDN عام للصفحات.
  static const String pageBaseUrl =
      'https://raw.githubusercontent.com/SakinaDevGroup/mushaf-tajweed-cdn/main/light';

  /// النسخة العادية (حروف سودا على ورق أبيض) — نفس الصفحات بنفس المقاس
  /// ومكان كل سطر، من غير ألوان تجويد. فهرسها بالبصمات في roaa-audio.
  static const String plainIndexUrl =
      'https://raw.githubusercontent.com/Salkhalifa202/roaa-audio/main/pages/index-plain.json';

  /// بصمة فهرس الصفحات العادية، زي أختها فوق.
  static const String indexPlainSha256 =
      'a188c100fc6d2e201f0f5eb4d2ac714163c089c968ab6f7bddebf30d7a3ac9bb';

  static const String plainBaseUrl =
      'https://raw.githubusercontent.com/SakinaDevGroup/mushaf-madani-cdn/main/light';

  /// مسار العيّنة المضمّنة لصفحة.
  static String sampleAsset(int page) =>
      'assets/quran-pages-sample/p${page.toString().padLeft(3, '0')}.webp';

  /// عيّنة النسخة العادية المضمّنة (نفس الصفحات السبع) — بتظهر فورًا لما
  /// المستخدم يقفل التلوين قبل ما الباقي يتنزّل.
  static String plainSampleAsset(int page) =>
      'assets/quran-pages-sample-plain/p${page.toString().padLeft(3, '0')}.png';

  /// عدد الصفحات المتنزّلة على الجهاز (للشاشة).
  static final ValueNotifier<int> downloaded = ValueNotifier<int>(0);

  /// حالة التنزيل: خامل / شغال / فشل.
  static final ValueNotifier<MushafPagesState> state =
      ValueNotifier<MushafPagesState>(MushafPagesState.idle);

  static final ValueNotifier<double> progress = ValueNotifier<double>(0);

  /// آخر رسالة خطأ، بتتعرض للمستخدم مع زرار «إعادة المحاولة».
  static final ValueNotifier<String?> error = ValueNotifier<String?>(null);

  static Directory? _dir;
  static bool _loading = false;

  static Future<Directory> _pagesDir() async {
    final Directory? cached = _dir;
    if (cached != null) return cached;
    final Directory base = await getApplicationSupportDirectory();
    final Directory dir = Directory('${base.path}/mushaf_pages');
    if (!await dir.exists()) await dir.create(recursive: true);
    _dir = dir;
    return dir;
  }

  /// المسار على الجهاز لو الصفحة متنزّلة، وإلا null.
  ///
  /// [plain] بيدوّر في مجلد النسخة العادية، فالنسختين بيتخزّنوا جنب بعض من
  /// غير ما يلخبطوا بعض.
  static String? fileFor(int page, {bool plain = false}) {
    final Directory? dir = plain ? _plainDir : _dir;
    if (dir == null) return null;
    final String path = '${dir.path}/p${page.toString().padLeft(3, '0')}.png';
    return File(path).existsSync() ? path : null;
  }

  /// تنزيل صفحة واحدة من النسخة العادية عند أول احتياج ليها (المستخدم لمس
  /// المفتاح) — مش بننزّل حاجة قبل كده. لو الصفحة مش موجودة بترجع false.
  static Future<bool> ensurePlainPage(int page) async {
    final Directory dir = await _plainDirOnce();
    final File target = File('${dir.path}/p${page.toString().padLeft(3, '0')}.png');
    if (await target.exists()) return true;
    try {
      final Map<String, dynamic> index = await _plainIndex();
      final List<dynamic> files = (index['files'] as List<dynamic>?) ?? <dynamic>[];
      Map<String, dynamic> entry = <String, dynamic>{};
      for (final dynamic raw in files) {
        if (raw is Map && raw['page'] == page) {
          entry = raw.cast<String, dynamic>();
          break;
        }
      }
      final String src = (entry['src'] as String?) ?? 'p$page.png';
      final String? sha = entry['sha256'] as String?;
      final http.Response res = await http
          .get(Uri.parse('$plainBaseUrl/$src'))
          .timeout(const Duration(seconds: 45));
      if (res.statusCode != 200) return false;
      final List<int> bytes = res.bodyBytes;
      if (sha != null && sha256.convert(bytes).toString() != sha) return false;
      await target.writeAsBytes(bytes, flush: true);
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<Directory>? _plainDirFuture;
  static Map<String, dynamic>? _plainIndexCache;

  static Future<Directory> _plainDirOnce() {
    final Future<Directory>? f = _plainDirFuture;
    if (f != null) return f;
    return _plainDirFuture = () async {
      final Directory base = await getApplicationSupportDirectory();
      final Directory dir = Directory('${base.path}/mushaf_pages_plain');
      if (!await dir.exists()) await dir.create(recursive: true);
      _plainDir = dir;
      return dir;
    }();
  }

  static Directory? _plainDir;

  static Future<Map<String, dynamic>> _plainIndex() async {
    final Map<String, dynamic>? cached = _plainIndexCache;
    if (cached != null) return cached;
    final http.Response res = await http
        .get(Uri.parse(plainIndexUrl))
        .timeout(const Duration(seconds: 30));
    if (res.statusCode != 200) throw Exception('فهرس الصفحات العادية ${res.statusCode}');
    return _plainIndexCache =
        (jsonDecode(res.body) as Map).cast<String, dynamic>();
  }

  /// بتحمّل العدد المتنزّل عند بداية التطبيق، عشان الشاشة تعرف تعرض
  /// «نزّل الصفحات» ولا لأ من غير ما تنتظر.
  static Future<void> init() async {
    try {
      final Directory dir = await _pagesDir();
      int count = 0;
      await for (final FileSystemEntity f in dir.list()) {
        if (f is File && f.path.endsWith('.png')) count++;
      }
      downloaded.value = count;
      if (count >= 604) state.value = MushafPagesState.ready;
    } catch (_) {
      // فشل قراءة المجلد مش مشكلة: الشاشة هتتعامل معاها كـ«مش متنزّل».
    }
  }

  /// تنزيل كل الصفحات الناقصة. آمن يتنادى أكتر من مرة.
  static Future<void> downloadAll() async {
    if (_loading) return;
    if (state.value == MushafPagesState.downloading) return;
    _loading = true;
    state.value = MushafPagesState.downloading;
    error.value = null;
    progress.value = 0;
    final Directory dir = await _pagesDir();
    try {
      final http.Response res =
          await http.get(Uri.parse(indexUrl)).timeout(const Duration(seconds: 30));
      if (res.statusCode != 200) {
        throw Exception('فهرس الصفحات رجع ${res.statusCode}');
      }
      // الفهرس نفسه لازم يطابق البصمة المثبّتة قبل ما نصدّق أي رابط جواه.
      final String expectedIndex =
          indexUrl == plainIndexUrl ? indexPlainSha256 : indexV2Sha256;
      final String actualIndex = sha256.convert(res.bodyBytes).toString();
      if (actualIndex != expectedIndex) {
        throw Exception('بصمة الفهرس غير مطابقة — الفهرس اتغيّر');
      }
      final Map<String, dynamic> index =
          (jsonDecode(res.body) as Map).cast<String, dynamic>();
      final List<dynamic> files = (index['files'] as List<dynamic>?) ?? <dynamic>[];
      if (files.isEmpty) throw Exception('الفهرس فاضي');
      int done = 0;
      for (final dynamic raw in files) {
        if (raw is! Map) continue;
        final int? page = raw['page'] is num ? (raw['page'] as num).toInt() : null;
        final String? name = raw['file'] is String ? raw['file'] as String : null;
        final String? sha = raw['sha256'] is String ? raw['sha256'] as String : null;
        if (page == null || name == null) continue;
        final File target = File('${dir.path}/$name');
        if (await target.exists()) {
          done++;
          continue;
        }
        final http.Response file = await http
            .get(Uri.parse('$pageBaseUrl/$name'))
            .timeout(const Duration(seconds: 45));
        if (file.statusCode != 200) {
          throw Exception('صفحة $page رجعت ${file.statusCode}');
        }
        final List<int> bytes = file.bodyBytes;
        if (sha != null && sha256.convert(bytes).toString() != sha) {
          throw Exception('بصمة صفحة $page غير مطابقة');
        }
        await target.writeAsBytes(bytes, flush: true);
        done++;
        downloaded.value = done;
        progress.value = done / files.length;
      }
      state.value = MushafPagesState.ready;
      progress.value = 1;
    } catch (e) {
      error.value = '$e';
      state.value = MushafPagesState.failed;
      // اللي اتنزّل صح بيفضل؛ إعادة المحاولة بتكمّل من عنده.
      int count = 0;
      await for (final FileSystemEntity f in dir.list()) {
        if (f is File && f.path.endsWith('.png')) count++;
      }
      downloaded.value = count;
    } finally {
      _loading = false;
    }
  }
}

enum MushafPagesState { idle, downloading, ready, failed }
