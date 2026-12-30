// طبعات المصحف كبيانات، مش ككود.
//
// الطبعة = manifest صغير (JSON) + ملف صفحات (zip). التطبيق ما بيعرفش أي طبعة
// قبل ما يقرا الـmanifest، فأي طبعة جديدة تتضاف من غير rebuild ولا مراجعة.
import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

/// طبعة واحدة كما هي معرَّفة في manifest.
class MushafEdition {
  const MushafEdition({
    required this.id,
    required this.name,
    required this.riwayah,
    required this.pageCount,
    required this.pageWidth,
    required this.pageHeight,
    required this.archiveUrl,
    required this.archiveBytes,
    required this.archiveSha256,
    this.note = '',
    this.thumbUrl = '',
    this.isDefault = false,
  });

  final String id;
  final String name;
  final String riwayah;
  final int pageCount;
  final int pageWidth;
  final int pageHeight;
  final String archiveUrl;
  final int archiveBytes;
  final String archiveSha256;
  final String note;
  final String thumbUrl;
  final bool isDefault;

  double get aspect => pageHeight / pageWidth;

  factory MushafEdition.fromJson(Map<String, dynamic> j) => MushafEdition(
        id: j['id'] as String,
        name: j['name'] as String,
        riwayah: (j['riwayah'] as String?) ?? 'حفص عن عاصم',
        pageCount: (j['pageCount'] as num?)?.toInt() ?? 604,
        pageWidth: (j['pageWidth'] as num?)?.toInt() ?? 1080,
        pageHeight: (j['pageHeight'] as num?)?.toInt() ?? 1543,
        archiveUrl: j['archiveUrl'] as String,
        archiveBytes: (j['archiveBytes'] as num?)?.toInt() ?? 0,
        archiveSha256: (j['archiveSha256'] as String?) ?? '',
        note: (j['note'] as String?) ?? '',
        thumbUrl: (j['thumbUrl'] as String?) ?? '',
        isDefault: (j['default'] as bool?) ?? false,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'riwayah': riwayah,
        'pageCount': pageCount,
        'pageWidth': pageWidth,
        'pageHeight': pageHeight,
        'archiveUrl': archiveUrl,
        'archiveBytes': archiveBytes,
        'archiveSha256': archiveSha256,
        'note': note,
        'thumbUrl': thumbUrl,
        'default': isDefault,
      };
}

/// حالة تنزيل طبعة.
enum EditionState { absent, downloading, ready, failed }

class EditionProgress {
  const EditionProgress(this.state, this.received, this.total);
  final EditionState state;
  final int received;
  final int total;
  double get fraction => total <= 0 ? 0 : (received / total).clamp(0.0, 1.0);
}

/// مخزن الطبعات: مجلد لكل طبعة تحت مجلد التطبيق.
///
/// التنزيل قابل للاستئناف: بنكتب في `.part` وبعدين نغيّر الاسم لما يكتمل،
/// فلو النت قطع في النص ما بنخسروش اللي اتنزّل.
class MushafEditionStore {
  MushafEditionStore(this.root);

  final Directory root;

  Directory dirFor(MushafEdition e) => Directory('${root.path}/${e.id}');
  File markerFor(MushafEdition e) => File('${dirFor(e).path}/.ready');

  Future<bool> isReady(MushafEdition e) => markerFor(e).exists();

  Future<List<MushafEdition>> installed(List<MushafEdition> all) async {
    final List<MushafEdition> out = <MushafEdition>[];
    for (final MushafEdition e in all) {
      if (await isReady(e)) out.add(e);
    }
    return out;
  }

  /// ينزّل أرشيف الطبعة ويفكّه. بيرجّع المسار أو null لو فشل.
  Future<Directory?> download(
    MushafEdition e, {
    void Function(EditionProgress)? onProgress,
  }) async {
    final Directory dir = dirFor(e);
    await dir.create(recursive: true);
    final File part = File('${dir.path}/pages.zip.part');
    final File zipFile = File('${dir.path}/pages.zip');

    int start = 0;
    if (await part.exists()) start = await part.length();
    if (start >= e.archiveBytes && e.archiveBytes > 0) start = 0;

    final HttpClient client = HttpClient();
    try {
      final HttpClientRequest req = await client.getUrl(Uri.parse(e.archiveUrl));
      if (start > 0) req.headers.set(HttpHeaders.rangeHeader, 'bytes=$start-');
      final HttpClientResponse res = await req.close();
      final int total = e.archiveBytes > 0
          ? e.archiveBytes
          : (res.contentLength > 0 ? res.contentLength + start : 0);
      int got = start;
      final IOSink sink =
          part.openWrite(mode: start > 0 ? FileMode.append : FileMode.write);
      onProgress?.call(EditionProgress(EditionState.downloading, got, total));
      await for (final List<int> chunk in res) {
        sink.add(chunk);
        got += chunk.length;
        onProgress?.call(EditionProgress(EditionState.downloading, got, total));
      }
      await sink.flush();
      await sink.close();
      if (await zipFile.exists()) await zipFile.delete();
      await part.rename(zipFile.path);
      await _extract(zipFile, dir);
      await markerFor(e).writeAsString(DateTime.now().toIso8601String());
      onProgress?.call(EditionProgress(EditionState.ready, got, total));
      return dir;
    } catch (_) {
      onProgress?.call(const EditionProgress(EditionState.failed, 0, 0));
      return null;
    } finally {
      client.close(force: true);
    }
  }

  /// فكّ الأرشيف عبر أداة النظام — مفيش حزمة ضغط في التطبيق.
  Future<void> _extract(File zipFile, Directory dir) async {
    final ProcessResult r = await Process.run(
      'unzip',
      <String>['-o', '-q', zipFile.path, '-d', dir.path],
    );
    if (r.exitCode != 0) {
      throw FileSystemException('unzip failed', zipFile.path);
    }
  }

  Future<void> remove(MushafEdition e) async {
    final Directory dir = dirFor(e);
    if (await dir.exists()) await dir.delete(recursive: true);
  }

  File pageFile(MushafEdition e, int page) =>
      File('${dirFor(e).path}/${e.id}_$page.webp');
}

/// كتالوج الطبعات: manifest واحد على الشبكة، ويتقرا عند أول تشغيل.
class MushafEditionCatalog {
  const MushafEditionCatalog({required this.catalogUrl, required this.store});

  final String catalogUrl;
  final MushafEditionStore store;

  static const String bundledFallbackId = 'hafs-mujawwad';

  Future<List<MushafEdition>> fetch() async {
    final HttpClient client = HttpClient();
    try {
      final HttpClientRequest req = await client.getUrl(Uri.parse(catalogUrl));
      final HttpClientResponse res = await req.close();
      final String body = await res.transform(utf8.decoder).join();
      final Map<String, dynamic> j =
          json.decode(body) as Map<String, dynamic>;
      final List<dynamic> list = (j['editions'] as List<dynamic>?) ?? <dynamic>[];
      return <MushafEdition>[
        for (final dynamic e in list)
          MushafEdition.fromJson(e as Map<String, dynamic>),
      ];
    } finally {
      client.close(force: true);
    }
  }
}

/// ألوان شاشة الاختيار — نفس أخضر الشاشة، مش لون جديد.
class EditionPalette {
  const EditionPalette._();
  static const Color chrome = Color(0xFF3F6B52);
  static const Color paper = Color(0xFFF7EFD8);
  static const Color ink = Color(0xFF1E3B2A);
  static const Color gold = Color(0xFFCE9E00);
}
