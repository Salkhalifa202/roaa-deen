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

  /// مكان الصور نفسه: مستودع CDN عام للصفحات.
  static const String pageBaseUrl =
      'https://raw.githubusercontent.com/SakinaDevGroup/mushaf-tajweed-cdn/main/light';

  /// مسار العيّنة المضمّنة لصفحة.
  static String sampleAsset(int page) =>
      'assets/quran-pages-sample/p${page.toString().padLeft(3, '0')}.webp';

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
  static String? fileFor(int page) {
    final Directory? dir = _dir;
    if (dir == null) return null;
    final String path =
        '${dir.path}/p${page.toString().padLeft(3, '0')}.png';
    return File(path).existsSync() ? path : null;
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
