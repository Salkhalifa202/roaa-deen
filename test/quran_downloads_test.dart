import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart' show sha256;
import 'package:deen/features/quran/quran_audio_source.dart';
import 'package:deen/features/quran/quran_downloads.dart';
import 'package:flutter_test/flutter_test.dart';

/// مدير التنزيل بيتجرّب بمصدر مزيّف: بنتحكّم في البايتات اللي بتوصل وفي
/// وقتها، فالحالات (تقدّم / إلغاء / فشل / استكمال) كلها بتتأكد بدون شبكة.
class _FakeSource implements QuranAudioSource {
  _FakeSource();

  int? bytes;
  String? sha;
  int? totalOnOpen;
  int? remoteSizeValue;

  final List<Completer<AudioDownloadStream>> opens =
      <Completer<AudioDownloadStream>>[];
  final List<int> requestedFrom = <int>[];
  int remoteSizeCalls = 0;

  @override
  Future<SurahAudioFile> surahFile(String recitationCode, int surah) async =>
      SurahAudioFile(
        url: 'https://example.test/$recitationCode/$surah.mp3',
        bytes: bytes,
        sha256: sha,
      );

  @override
  Future<int?> remoteSize(String url) async {
    remoteSizeCalls++;
    return remoteSizeValue;
  }

  @override
  Future<AudioDownloadStream> open(String url, {int fromByte = 0}) {
    requestedFrom.add(fromByte);
    final Completer<AudioDownloadStream> completer =
        Completer<AudioDownloadStream>();
    opens.add(completer);
    return completer.future;
  }
}

void main() {
  late Directory temp;
  late _FakeSource source;
  late QuranDownloads downloads;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('quran_audio_test');
    source = _FakeSource();
    downloads = QuranDownloads(
      source: source,
      storage: QuranAudioStorage(temp),
    );
  });

  tearDown(() async {
    if (await temp.exists()) await temp.delete(recursive: true);
  });

  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 30));

  /// بينتظر لحد ما التنزيل يفتح الاتصال فعلًا (start بتبدأ async).
  Future<StreamController<List<int>>> openStream({int? total}) async {
    for (int i = 0; i < 200 && source.opens.isEmpty; i++) {
      await settle();
    }
    final StreamController<List<int>> controller =
        StreamController<List<int>>();
    source.opens.last.complete(
      AudioDownloadStream(
        totalBytes: total,
        stream: controller.stream,
        resumed: source.requestedFrom.last > 0,
      ),
    );
    await settle();
    return controller;
  }

  test('تنزيل ناجح: الملف بيتكتب باسمه النهائي والحالة done', () async {
    final Future<void> run = downloads.start('husary/r1', 3);
    final StreamController<List<int>> stream = await openStream(total: 6);
    stream.add(<int>[1, 2, 3]);
    await settle();
    expect(downloads.taskFor('husary/r1', 3).received, 3);
    expect(downloads.taskFor('husary/r1', 3).progress, closeTo(0.5, 0.01));
    stream.add(<int>[4, 5, 6]);
    await stream.close();
    await run;

    expect(downloads.taskFor('husary/r1', 3).state, SurahDownloadState.done);
    final File file =
        downloads.storage.fileFor('husary/r1', 3);
    expect(await file.exists(), isTrue);
    expect(await file.readAsBytes(), <int>[1, 2, 3, 4, 5, 6]);
    expect(await downloads.storage.downloadedSurahs('husary/r1'), <int>{3});
  });

  test('الإلغاء بيمسح الملف الناقص وما بيسيبش أثر', () async {
    final Future<void> run = downloads.start('husary/r1', 4);
    final StreamController<List<int>> stream = await openStream(total: 10);
    stream.add(<int>[1, 2, 3]);
    await settle();
    downloads.cancel('husary/r1', 4);
    stream.add(<int>[4, 5]);
    await stream.close();
    await run;

    expect(downloads.taskFor('husary/r1', 4).state, SurahDownloadState.idle);
    expect(await downloads.storage.partFor('husary/r1', 4).exists(), isFalse);
    expect(await downloads.storage.fileFor('husary/r1', 4).exists(), isFalse);
  });

  test('الفشل بيسيب اللي اتنزّل، والتنزيل التاني بيكمّل منه', () async {
    final Future<void> first = downloads.start('husary/r1', 5);
    final StreamController<List<int>> stream = await openStream(total: 9);
    stream.add(<int>[1, 2, 3]);
    await settle();
    stream.addError(const SocketException('انقطع الاتصال'));
    await first;

    final SurahDownload failed = downloads.taskFor('husary/r1', 5);
    expect(failed.state, SurahDownloadState.failed);
    expect(failed.error, isNotNull);
    final File part = downloads.storage.partFor('husary/r1', 5);
    expect(await part.exists(), isTrue);
    expect(await part.length(), 3);

    final Future<void> second = downloads.start('husary/r1', 5);
    await settle();
    expect(source.requestedFrom.last, 3);
    final StreamController<List<int>> stream2 = await openStream(total: 9);
    expect(downloads.taskFor('husary/r1', 5).resuming, isTrue);
    stream2.add(<int>[4, 5, 6, 7, 8, 9]);
    await stream2.close();
    await second;

    expect(downloads.taskFor('husary/r1', 5).state, SurahDownloadState.done);
    expect(
      await downloads.storage.fileFor('husary/r1', 5).readAsBytes(),
      <int>[1, 2, 3, 4, 5, 6, 7, 8, 9],
    );
  });

  test('بصمة خاطئة معناها فشل، والملف ما بيتحوّلش لاسمه النهائي', () async {
    source.sha = 'deadbeef';
    final Future<void> run = downloads.start('husary/r1', 6);
    final StreamController<List<int>> stream = await openStream(total: 3);
    stream.add(<int>[1, 2, 3]);
    await stream.close();
    await run;

    expect(downloads.taskFor('husary/r1', 6).state, SurahDownloadState.failed);
    expect(await downloads.storage.fileFor('husary/r1', 6).exists(), isFalse);
  });

  test('البصمة الصحيحة بتعدّي', () async {
    final List<int> data = <int>[9, 8, 7, 6];
    source.sha = sha256.convert(data).toString();
    final Future<void> run = downloads.start('husary/r1', 7);
    final StreamController<List<int>> stream = await openStream(total: 4);
    stream.add(data);
    await stream.close();
    await run;
    expect(downloads.taskFor('husary/r1', 7).state, SurahDownloadState.done);
  });

  test('الحجم بيتعرض من الـAPI قبل التنزيل، ولو مش موجود بييجي من السيرفر', () async {
    source.bytes = 12345;
    expect(await downloads.sizeFor('husary/r1', 1), 12345);
    expect(source.remoteSizeCalls, 0);

    source.bytes = null;
    source.remoteSizeValue = 777;
    expect(await downloads.sizeFor('husary/r1', 1), 777);
    expect(source.remoteSizeCalls, 1);
  });

  test('الحذف بيشيل الملف وبيحدّث قايمة المتاح أوفلاين', () async {
    final Future<void> run = downloads.start('husary/r1', 8);
    final StreamController<List<int>> stream = await openStream(total: 2);
    stream.add(<int>[1, 2]);
    await stream.close();
    await run;
    expect(await downloads.storage.isDownloaded('husary/r1', 8), isTrue);

    await downloads.delete('husary/r1', 8);
    expect(await downloads.storage.isDownloaded('husary/r1', 8), isFalse);
    expect(await downloads.storage.downloadedSurahs('husary/r1'), isEmpty);
  });

  test('مسار التخزين بيتعامل مع الشرطة في كود التلاوة', () {
    expect(
      downloads.storage.folderFor('mahmoud-husary/r1').path,
      endsWith('mahmoud-husary-r1'),
    );
    expect(
      downloads.storage.fileFor('mahmoud-husary/r1', 18).path,
      endsWith('mahmoud-husary-r1/018.mp3'),
    );
  });
}
