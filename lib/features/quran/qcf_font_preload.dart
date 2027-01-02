// تحميل خطوط صفحات QCF قبل أول رسم.
//
// السبب: تسجيل الخط من جوه ويدجت الصفحة (بعد أول إطار) بيسجّل العائلة لكن
// النص بيرسم مربّعات — في بيت الاختبار وعلى الجهاز. نفس الخط لو اتسجّل
// قبل أول إطار بيرسم عادي. فالتسجيل بيتعمل هنا مرة واحدة لكل صفحة، قبل
// ما الصفحة تتبني، والويدجت بيستنى النتيجة بدل ما يسجّل بنفسه.
import 'dart:typed_data';

import 'package:flutter/services.dart' show AssetBundle, ByteData, FontLoader;

import 'qcf_page.dart';

/// خطوط الصفحات المسجّلة في التشغيل الحالي.
class QcfFonts {
  QcfFonts._();

  static final Set<int> _done = <int>{};
  static final Map<int, Future<void>> _running = <int, Future<void>>{};

  /// هل خط الصفحة دي مسجّل خلاص؟
  static bool isLoaded(int page) => _done.contains(page);

  /// يسجّل خط الصفحة مرة واحدة. بيرجع بسرعة لو مسجّل أو بيتحمّل دلوقتي.
  /// الفشل مش بيُفشل الشاشة: الصفحة بتقع على صورتها زي ما هي.
  static Future<void> ensure(int page, {QcfPageSource? source}) {
    if (_done.contains(page)) return Future<void>.value();
    final Future<void>? running = _running[page];
    if (running != null) return running;
    final Future<void> job = _load(page, source);
    _running[page] = job;
    return job;
  }

  static Future<void> _load(int page, QcfPageSource? source) async {
    final QcfPageSource src = source ?? AssetQcfPageSource();
    try {
      final Uint8List? font = await src.fontFor(page);
      if (font == null) return;
      final FontLoader loader = FontLoader(qcfFamily(page))
        ..addFont(Future<ByteData>.value(ByteData.sublistView(font)));
      await loader.load();
      _done.add(page);
    } catch (_) {
      // خط مش متاح: الصفحة بتقع على الصورة، مش على مربّعات.
    } finally {
      _running.remove(page);
    }
  }

  /// للاختبارات: ينسى اللي اتسجّل.
  static void resetForTest() {
    _done.clear();
    _running.clear();
  }

  /// يسجّل خط الصفحة من باندل معيّن (الاختبارات بتقرا من ملفات).
  static Future<void> ensureWithBundle(int page, AssetBundle bundle) =>
      ensure(page, source: AssetQcfPageSource(bundle: bundle));
}
