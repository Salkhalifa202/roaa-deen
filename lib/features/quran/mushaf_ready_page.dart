// صفحة المصحف الجاهزة: الصورة هي الصفحة، والشريط ورقم الصفحة بيتحطوا فوق
// المساحة البيضا اللي جوه الورقة نفسها.
//
// الورقة مقاسها ثابت ١٠٨٠×٢١٦٠ لكل الصفحات، والزخرفة والتجويد وأرقام
// الآيات كلهم جوه الصورة. اللي بنضيفه هنا حاجتين بس، وكل واحدة في المكان
// اللي المطبوعة بتحطها فيه:
//
//   • شريط رفيع فوق: الجزء والحزب على اليمين، واسم السورة على الشمال.
//   • رقم الصفحة في خرطوشة صغيرة تحت.
//
// الاتنين محسوبين بنسب من الورقة، فبيقعوا في نفس المكان على أي شاشة.
import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, ByteData, rootBundle;
import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import '../../core/strings.dart';
import 'mushaf_ayah_overlay.dart';
import 'mushaf_page_images.dart';

/// ورقة الصفحة الجاهزة بالبكسل: نفس المقاس لكل الصفحات.
const Size kReadySheet = Size(1080, 2160);

/// بيانات الصفحة اللي مش جوه الصورة: الجزء والحزب والسور.
class MushafPageMeta {
  const MushafPageMeta({
    required this.page,
    required this.juz,
    required this.hizb,
    required this.surahs,
    required this.names,
  });

  final int page;
  final int juz;
  final int hizb;
  final List<int> surahs;
  final List<String> names;

  /// اسم الشريط: سورة واحدة، أو «الإخلاص · الفلق · الناس» لصفحات آخر المصحف.
  String get label => names.join(' · ');

  factory MushafPageMeta.fromJson(int page, Map<String, dynamic> json) {
    return MushafPageMeta(
      page: page,
      juz: (json['juz'] as num?)?.toInt() ?? 1,
      hizb: (json['hizb'] as num?)?.toInt() ?? 1,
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
/// بيتحمّل مرة واحدة، وكل الصفحات الـ٦٠٤ جواه — الجزء والحزب واسم السورة
/// لكل صفحة، مأخوذين من أول آية على الصفحة في مصحف مجمع الملك فهد.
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

/// صفحة كاملة جاهزة، ومعاها الشريط العلوي ورقم الصفحة.
///
/// [shapes] مضلّعات الآيات بنسب من الورقة (٠..١) — لو موجودة، التظليل بيتحسب
/// على نفس مكان الصورة بعد التكبير.
class MushafReadyPage extends StatelessWidget {
  const MushafReadyPage({
    super.key,
    required this.pageNumber,
    required this.meta,
    this.brightness = Brightness.light,
    this.shapes = const <MushafAyahShape>[],
    this.playing,
    this.highlight,
  });

  final int pageNumber;
  final MushafPageMeta meta;
  final Brightness brightness;

  final List<MushafAyahShape> shapes;
  final int? playing;
  final Color? highlight;

  bool get _night => brightness == Brightness.dark;

  Color get _paper => _night ? kPagePaperNight : kPagePaperDay;

  /// لون الشريط ورقم الصفحة: ذهبي مطفي، مش أسود — عشان يبان مطبوع مش واجهة.
  Color get _chrome => _night ? const Color(0xFF9C8B6A) : const Color(0xFF8A7550);

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _paper,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints c) {
          // الورقة بتاخد أكبر مقاس ممكن مع الحفاظ على ١:٢ — العرض أولًا،
          // ولو الطول مش كفاية بتصغر بالطول.
          final double k = (c.maxWidth / kReadySheet.width).clamp(
            0.0,
            c.maxHeight / kReadySheet.height,
          ).toDouble();
          final double w = kReadySheet.width * k;
          final double h = kReadySheet.height * k;
          final double dx = (c.maxWidth - w) / 2;
          final double dy = (c.maxHeight - h) / 2;
          return Stack(
            children: <Widget>[
              Positioned(
                left: dx,
                top: dy,
                width: w,
                height: h,
                child: Image.asset(
                  imagePathFor(pageNumber, brightness: brightness),
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.medium,
                  gaplessPlayback: true,
                ),
              ),
              if (shapes.isNotEmpty)
                Positioned(
                  left: dx,
                  top: dy,
                  width: w,
                  height: h,
                  child: MushafAyahOverlay(
                    shapes: shapes,
                    playing: playing,
                    color: highlight,
                    imageRect: Rect.fromLTWH(0, 0, w, h),
                  ),
                ),
              Positioned(
                left: dx,
                top: dy + 8 * k,
                width: w,
                height: 72 * k,
                child: _strip(k),
              ),
              Positioned(
                left: dx,
                top: dy + 2090 * k,
                width: w,
                height: 62 * k,
                child: _pageNumber(k),
              ),
            ],
          );
        },
      ),
    );
  }

  /// الشريط العلوي: الجزء والحزب يمين، اسم السورة شمال، وخط رفيع تحته.
  Widget _strip(double k) {
    final TextStyle style = TextStyle(
      fontFamily: 'Amiri',
      fontSize: 26 * k,
      height: 1.0,
      color: _chrome,
    );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 44 * k),
      child: Column(
        children: <Widget>[
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Text(
                  '${S.quranJuz} ${arabicNumber(meta.juz)}'
                  ' · ${S.quranHizb} ${arabicNumber(meta.hizb)}',
                  style: style,
                ),
                const Spacer(),
                Flexible(
                  child: Text(
                    meta.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: style,
                  ),
                ),
              ],
            ),
          ),
          Container(height: 1 * k, color: _chrome.withValues(alpha: 0.35)),
        ],
      ),
    );
  }

  /// رقم الصفحة في خرطوشة: بيضة رفيعة بإطار ذهبي، والرقم جواها.
  Widget _pageNumber(double k) {
    return Center(
      child: Container(
        width: 96 * k,
        height: 44 * k,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22 * k),
          border: Border.all(color: _chrome.withValues(alpha: 0.55), width: 1.2 * k),
        ),
        child: Text(
          arabicNumber(pageNumber),
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: 24 * k,
            height: 1.0,
            color: _chrome,
          ),
        ),
      ),
    );
  }
}
