// صفحة المصحف الجاهزة: الصورة هي الصفحة، واللي حواليها بيدار حولها.
//
// الورقة مقاسها ثابت ١٠٨٠×٢١٦٠ لكل الصفحات، والزخرفة والتجويد وأرقام
// الآيات كلهم جوه الصورة. الشاشة من فوق لتحت:
//
//   ١. شريط رفيع في المساحة البيضا فوق الصفحة: الجزء والحزب يمين، واسم
//      السورة شمال. صغير وهادي — مش شريط تطبيق.
//   ٢. الصفحة: مقصوص ٢٠٠ بكسل من فوق ومن تحت، والباقي مكبّر لحد ما يملأ
//      العرض. نفس المقاس لكل الصفحات.
//   ٣. مفتاح ألوان التجويد، سطرين — بيظهر بس لما التجويد شغال.
//   ٤. سطر الحالة: سورة النور · ٣٥٠ · جزء ١٨ · الحزب ٣٥.
//
// ألوان المفتاح هي قيم CPAL اللي جوه خط الصفحة نفسه (COLR/CPAL)، مش ألوان
// مخترعة: النهار من اللوحة ٠ والليل من اللوحة ١، ونفس اللي بيترسم بيه النص.
import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, ByteData, rootBundle;
import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import 'mushaf_ayah_overlay.dart';
import 'mushaf_page_images.dart';

/// ورقة الصفحة الجاهزة بالبكسل: نفس المقاس لكل الصفحات.
const Size kReadySheet = Size(1080, 2160);

/// اللي بيتقص من فوق وتحت كل صفحة قبل التكبير.
///
/// ٩٠ و٥٠ مش أرقام مزاج: قِسنا حدود الحبر في الـ٦٠٤ صفحة كلها، وأعلى حبر
/// في أي صفحة بيبدأ عند ٩٧ بكسل وأوّط حبر بينتهي عند ٢١٠٧. فالقص ده آمن
/// على كل الصفحات ومابياكلش شريط سورة ولا كلمة.
const double kPageCropTop = 90;
const double kPageCropBottom = 50;

/// ارتفاع الصفحة الظاهر بعد القص، من الورقة (٢١٦٠ − ٢٠٠ − ٢٠٠).
const double kVisibleSheetHeight = 2160 - kPageCropTop - kPageCropBottom;

/// بيانات الصفحة اللي مش جوه الصورة: الجزء والحزب والربع والسور.
class MushafPageMeta {
  const MushafPageMeta({
    required this.page,
    required this.juz,
    required this.hizb,
    required this.surahs,
    required this.names,
    this.rub = 1,
  });

  final int page;
  final int juz;
  final int hizb;

  /// الربع جوه الحزب: ١..٤.
  final int rub;

  final List<int> surahs;
  final List<String> names;

  /// اسم الشريط: سورة واحدة، أو «الإخلاص · الفلق · الناس» لآخر المصحف.
  String get label => names.join(' · ');

  /// علامة الربع زي ما المطبوعة بتكتبها: ¼ ½ ¾ — والربع الأخير بلا علامة
  /// لأن حدوده هي حد الحزب نفسه.
  String? get rubMark => switch (rub) {
        1 => '¼',
        2 => '½',
        3 => '¾',
        _ => null,
      };

  factory MushafPageMeta.fromJson(int page, Map<String, dynamic> json) {
    return MushafPageMeta(
      page: page,
      juz: (json['juz'] as num?)?.toInt() ?? 1,
      hizb: (json['hizb'] as num?)?.toInt() ?? 1,
      rub: (json['rub'] as num?)?.toInt() ?? 1,
      surahs: <int>[
        for (final dynamic s in (json['surahs'] as List<dynamic>? ?? <dynamic>[]))
          (s as num).toInt(),
      ],
      names: <String>[
        for (final dynamic n in (json['names'] as List<dynamic>? ?? <dynamic>[]))
          n as String,
      ],
    );
  }
}

/// جدول بيانات الصفحات: `assets/data/mushaf_pages_meta.json`.
///
/// بيتحمّل مرة واحدة، وكل الصفحات الـ٦٠٤ جواه — الجزء والحزب والربع واسم
/// السورة لكل صفحة، مأخوذين من أول آية على الصفحة.
class MushafPagesMeta {
  MushafPagesMeta._(this._pages);

  final Map<int, MushafPageMeta> _pages;

  static MushafPagesMeta? _cached;

  static Future<MushafPagesMeta> load({AssetBundle? bundle}) async {
    final MushafPagesMeta? cached = _cached;
    if (cached != null) return cached;
    final ByteData data =
        await (bundle ?? rootBundle).load('assets/data/mushaf_pages_meta.json');
    final Map<String, dynamic> json =
        jsonDecode(utf8.decode(data.buffer.asUint8List()))
            as Map<String, dynamic>;
    final Map<String, dynamic> pages =
        (json['pages'] as Map).cast<String, dynamic>();
    final Map<int, MushafPageMeta> out = <int, MushafPageMeta>{};
    pages.forEach((String key, dynamic value) {
      final int page = int.parse(key);
      out[page] = MushafPageMeta.fromJson(
        page,
        (value as Map).cast<String, dynamic>(),
      );
    });
    return _cached = MushafPagesMeta._(out);
  }

  MushafPageMeta? of(int page) => _pages[page];
}

/// الشاشة كلها: صورة الصفحة في نص الشاشة، مسافة فوق = مسافة تحت.
class MushafReadyPage extends StatelessWidget {
  const MushafReadyPage({
    super.key,
    required this.pageNumber,
    required this.meta,
    this.brightness = Brightness.light,
    this.shapes = const <MushafAyahShape>[],
    this.playing,
    this.highlight,
    this.imageOverride,
  });

  final int pageNumber;
  final MushafPageMeta meta;
  final Brightness brightness;

  final List<MushafAyahShape> shapes;
  final int? playing;
  final Color? highlight;

  /// صورة الصفحة جاهزة من بره — الاختبارات بتحمّلها من الملف مباشرة،
  /// والتطبيق بيسيبها فاضية عشان يقراها من الأصول.
  final ImageProvider? imageOverride;

  bool get _night => brightness == Brightness.dark;

  Color get _paper => _night ? kPagePaperNight : kPagePaperDay;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _paper,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints c) {
            final double w = c.maxWidth;
            final double pageH = w * kVisibleSheetHeight / kReadySheet.width;
            // الصفحة في نص الشاشة رأسيًا بالظبط: نفس المسافة فوق ونفس
            // المسافة تحت. الصفحات القصيرة بتتوسّط، مش بتتمدّد.
            return Column(
              children: <Widget>[
                const Spacer(),
                SizedBox(width: w, height: pageH, child: _page(w)),
                const Spacer(),
              ],
            );
          },
        ),
      ),
    );
  }

  /// الصورة كاملة، مقصوص منها [kPageCropTop] فوق و[kPageCropBottom] تحت،
  /// والباقي مكبّر لحد ما يملأ العرض.
  Widget _page(double w) {
    final double k = w / kReadySheet.width;
    final double fullH = kReadySheet.height * k;
    return ClipRect(
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: <Widget>[
          Positioned(
            left: 0,
            top: -kPageCropTop * k,
            width: w,
            height: fullH,
            child: Image(
              image: imageOverride ??
                  AssetImage(imagePathFor(pageNumber, brightness: brightness)),
              fit: BoxFit.fill,
              filterQuality: FilterQuality.medium,
              gaplessPlayback: true,
              // صفحة ناقصة تبان كلام مكتوب، مش ورقة بيضا فاضية.
              errorBuilder: (BuildContext context, Object error, StackTrace? s) {
                return Center(
                  child: Text(
                    'الصفحة ${arabicNumber(pageNumber)} — الصورة مش موجودة',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      decoration: TextDecoration.none,
                    ),
                  ),
                );
              },
            ),
          ),
          if (shapes.isNotEmpty)
            Positioned.fill(
              child: MushafAyahOverlay(
                shapes: shapes,
                playing: playing,
                color: highlight,
                imageRect: Rect.fromLTWH(0, -kPageCropTop * k, w, fullH),
              ),
            ),
        ],
      ),
    );
  }
}
