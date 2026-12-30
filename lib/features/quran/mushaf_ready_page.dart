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
import '../../core/strings.dart';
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

/// بند واحد في مفتاح التجويد: الاسم زي ما المطبوعة بتكتبه، واللون من
/// باليت الخط.
class TajweedLegendItem {
  const TajweedLegendItem(this.label, this.day, this.night);

  final String label;

  /// لون اللوحة ٠ (النهار) — نفس قيم CPAL في خط الصفحة.
  final Color day;

  /// لون اللوحة ١ (الليل).
  final Color night;

  Color of(Brightness b) => b == Brightness.dark ? night : day;
}

/// مفتاح التجويد: تسع قواعد، بنفس ترتيب ونص المطبوعة.
const List<TajweedLegendItem> kTajweedLegend = <TajweedLegendItem>[
  TajweedLegendItem(
    'مد ٦ حركات لزوماً',
    Color(0xFFB50000),
    Color(0xFFE30000),
  ),
  TajweedLegendItem(
    'مد ٢ أو ٤ أو ٦ جوازاً',
    Color(0xFF2FADFF),
    Color(0xFF00DEFF),
  ),
  TajweedLegendItem(
    'مد واجب ٤ أو ٥ حركات',
    Color(0xFFF40000),
    Color(0xFFE30000),
  ),
  TajweedLegendItem(
    'مد جائز ٢ أو ٤ أو ٦',
    Color(0xFF3F48E6),
    Color(0xFF3C84D5),
  ),
  TajweedLegendItem(
    'إخفاء ومواقع الغنة',
    Color(0xFF09B000),
    Color(0xFF26B55D),
  ),
  TajweedLegendItem(
    'إدغام وما لا يُلفظ',
    Color(0xFFA5A5A5),
    Color(0xFF999999),
  ),
  TajweedLegendItem(
    'مدّ حركتان',
    Color(0xFFCC9E00),
    Color(0xFFAA8A1C),
  ),
  TajweedLegendItem(
    'قلقة',
    Color(0xFFFF7B00),
    Color(0xFFFF8E3B),
  ),
  TajweedLegendItem(
    'تفخيم',
    Color(0xFF2CA4AB),
    Color(0xFF009B68),
  ),
];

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

/// الشاشة كاملة: الشريط، الصفحة، مفتاح التجويد، وسطر الحالة.
class MushafReadyPage extends StatelessWidget {
  const MushafReadyPage({
    super.key,
    required this.pageNumber,
    required this.meta,
    this.brightness = Brightness.light,
    this.tajweed = true,
    this.shapes = const <MushafAyahShape>[],
    this.playing,
    this.highlight,
    this.imageOverride,
  });

  final int pageNumber;
  final MushafPageMeta meta;
  final Brightness brightness;

  /// التجويد شغال: المفتاح ظاهر. لما يتقفل، المفتاح بيختفي والصفحة بتاخد
  /// المساحة بتاعته.
  final bool tajweed;

  final List<MushafAyahShape> shapes;
  final int? playing;
  final Color? highlight;

  /// صورة الصفحة جاهزة من بره — الاختبارات بتحمّلها من الملف مباشرة،
  /// والتطبيق بيسيبها فاضية عشان يقراها من الأصول.
  final ImageProvider? imageOverride;

  bool get _night => brightness == Brightness.dark;

  Color get _paper => _night ? kPagePaperNight : kPagePaperDay;

  /// لون الشريط وسطر الحالة: ذهبي مطفي، مش أسود — يبان مطبوع مش واجهة.
  Color get _chrome =>
      _night ? const Color(0xFF9C8B6A) : const Color(0xFF8A7550);

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _paper,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints c) {
            final double w = c.maxWidth;
            final double pageH = w * kVisibleSheetHeight / kReadySheet.width;
            return Column(
              children: <Widget>[
                _strip(w),
                const Spacer(),
                SizedBox(
                  width: w,
                  height: pageH,
                  child: _page(w),
                ),
                const Spacer(),
                if (tajweed) _legend(w),
                _status(w),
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
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      color: _chrome,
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

  /// الشريط العلوي: الجزء والحزب يمين، اسم السورة شمال.
  Widget _strip(double w) {
    final TextStyle style = TextStyle(
      fontFamily: 'Amiri',
      fontSize: 13,
      height: 1.0,
      color: _chrome,
      // السمة بترث خط تحته، والشريط لازم يبقى نضيف.
      decoration: TextDecoration.none,
    );
    final String juzHizb = '${S.quranJuz} ${arabicNumber(meta.juz)}'
        ' · ${S.quranHizb} ${arabicNumber(meta.hizb)}';
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
      child: Row(
        children: <Widget>[
          Text(juzHizb, style: style),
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
    );
  }

  /// مفتاح التجويد: سطرين، نقطة لون صغيرة واسم القاعدة. من غير خلفية ولا
  /// إطار — الورق أبيض والمساحة بيضا.
  Widget _legend(double w) {
    Widget row(List<TajweedLegendItem> items) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          for (final TajweedLegendItem item in items) _legendItem(item),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
      child: Column(
        children: <Widget>[
          row(kTajweedLegend.sublist(0, 5)),
          const SizedBox(height: 6),
          row(kTajweedLegend.sublist(5)),
        ],
      ),
    );
  }

  Widget _legendItem(TajweedLegendItem item) {
    return Flexible(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: item.of(brightness),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.clip,
                softWrap: false,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 8,
                  height: 1.0,
                  color: _chrome,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// رقم الصفحة لوحده في خرطوشة صغيرة تحت. الجزء والحزب والسورة فوق في
  /// الشريط، فمفيش تكرار.
  Widget _status(double w) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _chrome.withValues(alpha: 0.5),
              width: 0.8,
            ),
          ),
          child: Text(
            arabicNumber(pageNumber),
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 12,
              height: 1.0,
              color: _chrome,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ),
    );
  }
}
