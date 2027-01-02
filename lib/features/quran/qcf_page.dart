// صفحة مصحف بخط QCF: تحميل خط الصفحة ونصها المشفّر، ورسمها بالتركيب اللي
// اتقاس من صفحة المستخدم المطبوعة.
//
// كل صفحة ليها خطها ونصها. النص لازم يكون بترميز نفس إصدار الخط: V4 بياخد
// code_v2، ولو اتدى ترميز V1 بيرسم مربّعات فاضية — ده حصل فعلًا واتسجّل في
// docs/asset-sources.md.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart' show AssetBundle, ByteData, rootBundle;
import 'package:material_ui/material_ui.dart';

import 'mushaf_ayah_overlay.dart';
import 'mushaf_layout.dart';
import 'mushaf_page_composition.dart';
import 'qcf_font_preload.dart';

/// مصدر خطوط الصفحات ونصوصها. الواجهة موجودة عشان الصفحة تتجرّب من غير
/// ما الـ٦٠٤ خط يكونوا في الشجرة.
abstract class QcfPageSource {
  /// بايتات خط الصفحة، أو null لو الصفحة مش متاحة.
  Future<Uint8List?> fontFor(int page);

  /// سطور الصفحة بترميز الخط، من أول سطر آية لآخر سطر.
  Future<List<String>?> linesFor(int page);
}

/// المصدر الافتراضي: الأصول اللي بتتشحن مع التطبيق.
class AssetQcfPageSource implements QcfPageSource {
  AssetQcfPageSource({this.bundle, this.root = 'assets/quran/qcf'});

  /// نفس المصدر بباندل مختلف: الويدجت بياخد DefaultAssetBundle من الشجرة،
  /// فالاختبارات بتقدر تمرّر أصول من الملفات بدل rootBundle.
  AssetQcfPageSource withBundle(AssetBundle bundle) =>
      AssetQcfPageSource(bundle: bundle, root: root);

  final AssetBundle? bundle;
  final String root;

  AssetBundle get _assets => bundle ?? rootBundle;

  String fontKey(int page) => '$root/p${page.toString().padLeft(3, '0')}.ttf';

  String textKey(int page) => '$root/p${page.toString().padLeft(3, '0')}.json';

  @override
  Future<Uint8List?> fontFor(int page) async {
    try {
      final ByteData data = await _assets.load(fontKey(page));
      return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<String>?> linesFor(int page) async {
    try {
      final ByteData data = await _assets.load(textKey(page));
      // الملف UTF-8: القراءة بـfromCharCodes بتاخد البايتات كأنها نقاط كود،
      // فالنص بيطلع مشوّه (ef b1 81 بدل fc41) والخط بيرسم مربّعات — على
      // الجهاز زي بيت الاختبار. لازم فك ترميز UTF-8.
      final String raw = utf8.decode(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
      final Map<String, dynamic> json =
          const JsonDecoder().convert(raw) as Map<String, dynamic>;
      final List<int> keys = json.keys.map(int.parse).toList()..sort();
      return <String>[for (final int k in keys) json['$k'] as String];
    } catch (_) {
      return null;
    }
  }
}

/// عائلة الخط لكل صفحة: الخطوط بتتسجّل باسم واحد لكل صفحة عشان صفحتين
/// مختلفتين ما يتلخبطوش.
String qcfFamily(int page) => 'QCF$page';

/// صفحة واحدة جاهزة للعرض.
class QcfMushafPage extends StatefulWidget {
  const QcfMushafPage({
    super.key,
    required this.pageNumber,
    required this.source,
    this.juzLabel,
    this.surahLabel,
    this.band,
    this.geometry = const MushafPageGeometry(),
    this.fontSize = 62,
    this.fallback,
    this.layoutLines,
    this.playingAyah,
    this.onAyahTap,
  });

  final int pageNumber;
  final QcfPageSource source;
  final String? juzLabel;
  final String? surahLabel;
  final Widget? band;
  final MushafPageGeometry geometry;
  final double fontSize;

  /// سطور تخطيط الصفحة المطبوعة، لمس الآيات.
  final List<MushafLine>? layoutLines;

  /// الآية اللي بتتلا دلوقتي.
  final int? playingAyah;

  /// الآية اللي اتلمست على الصفحة المرسومة.
  final ValueChanged<MushafAyahShape?>? onAyahTap;

  /// لو خط الصفحة أو نصها مش موجودين على الجهاز، بنعرض ده بدل رسالة خطأ.
  /// لسه فيه صفحات ليها صور من الإصدار القديم، والانتقال بيحصل صفحة بصفحة.
  final Widget? fallback;

  @override
  State<QcfMushafPage> createState() => _QcfMushafPageState();
}

class _QcfMushafPageState extends State<QcfMushafPage> {
  List<String>? _lines;
  bool _failed = false;

  /// الخط لازم يكون مسجّل قبل رسم النص: الرسم بخط مش مسجّل بيطلّع
  /// مربّعات، وده أسوأ من الانتظار لحظة.
  bool _fontReady = false;

  QcfPageSource? _source;

  @override
  void initState() {
    super.initState();
    _source = widget.source;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final QcfPageSource source = widget.source;
    final QcfPageSource resolved = source is AssetQcfPageSource
        ? source.withBundle(DefaultAssetBundle.of(context))
        : source;
    if (!identical(resolved, _source)) {
      _source = resolved;
      _lines = null;
      _fontReady = false;
      _failed = false;
      _load();
    }
  }

  @override
  void didUpdateWidget(QcfMushafPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageNumber != widget.pageNumber ||
        oldWidget.source != widget.source) {
      _lines = null;
      _fontReady = false;
      _failed = false;
      _load();
    }
  }

  Future<void> _load() async {
    final int page = widget.pageNumber;
    final QcfPageSource source = _source ?? widget.source;
    // الخط بيتسجّل من الـpreloader، مش من هنا: التسجيل بعد أول إطار
    // بيسجّل العائلة والنص بيرسم مربّعات. لو الخط مش متاح، بنقع على الصورة.
    await QcfFonts.ensure(page, source: source);
    final List<String>? lines = await source.linesFor(page);
    if (!mounted || page != widget.pageNumber) return;
    if (!QcfFonts.isLoaded(page) || lines == null || lines.isEmpty) {
      setState(() => _failed = true);
      return;
    }
    setState(() {
      _lines = lines;
      _fontReady = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<String>? lines = _lines;
    if (_failed || (lines != null && !_fontReady)) {
      if (widget.fallback != null) return widget.fallback!;
      // صفحة مش متاحة: بلاش نعرض صفحة ناقصة أو بيضا. رسالة واضحة.
      return Center(
        child: Text(
          'الصفحة ${widget.pageNumber} غير متاحة على الجهاز',
          textDirection: TextDirection.rtl,
          style: const TextStyle(fontFamily: 'Cairo', fontSize: 14),
        ),
      );
    }
    if (lines == null) {
      return const Center(child: CircularProgressIndicator());
    }
    // الصفحة مرسومة على إطار ١٠٨٠×٢٣٠٧ ثابت، والـFittedBox بيصغّرها
    // كوحدة واحدة على أي شاشة — من غير ما نلمس أي إحداثي جواها.
    return FittedBox(
      fit: BoxFit.contain,
      child: MushafPageComposition(
      pageNumber: widget.pageNumber,
      geometry: widget.geometry,
      juzLabel: widget.juzLabel,
      surahLabel: widget.surahLabel,
      band: widget.band,
        block: QcfLines(
          lines: lines,
          pitch: widget.geometry.pitch,
          fontFamily: qcfFamily(widget.pageNumber),
          fontSize: widget.fontSize,
          pageNumber: widget.pageNumber,
          layoutLines: widget.layoutLines,
          playingAyah: widget.playingAyah,
          onAyahTap: widget.onAyahTap,
        ),
      ),
    );
  }
}
