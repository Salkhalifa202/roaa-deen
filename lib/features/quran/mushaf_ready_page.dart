// صفحة المصحف الجاهزة: الورقة المطبوعة جوه إطارها المطبوع.
//
// الورقة مقاسها ثابت ١٠٨٠×٢١٦٠ لكل الصفحات، والزخرفة والتجويد وأرقام
// الآيات كلهم جوه الصورة. الشاشة من فوق لتحت:
//
//   ١. إطار الصفحة المطبوع (صورة واحدة، نصها شفاف) بيملأ المساحة كلها من
//      الحرف للحرف. متتبَّع من مصحف المدينة الممتازة بتاع مجمع الملك فهد.
//   ٢. الورقة كاملة جوه نافذة الإطار، بعرضها بالظبط، ومتوسّطة رأسيًا.
//      مفيش قص ومفيش تكبير: كل الصفحات بنفس المقاس ونفس الهوامش المطبوعة،
//      والصفحات القصيرة (الفاتحة، البقرة ١–٥) بتتوسّط زي المطبوعة.
//   ٣. سطر الحالة تحت الإطار: الجزء والحزب ورقم الصفحة واسم السورة.
//
// الشريط الأزرق اللي كنا راسمينه فوق الصورة اتشال: اسم السورة موجود في
// الشريط المطبوع اللي جوه الورقة نفسها.
import 'dart:math' as math;
import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, ByteData, rootBundle;
import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import 'mushaf_ayah_overlay.dart';
import 'mushaf_page_images.dart';
import 'mushaf_style.dart';

/// ورقة الصفحة الجاهزة بالبكسل: نفس المقاس لكل الصفحات.
/// مقاس ورقة الصفحة اللي بنرسمها إحنا: النافذة ١٠٨٠×١٧٣٦ (نفس نسبة
/// نافذة إطار ١٤٤١ عند عرض ١٠٨٠). الصور القديمة كانت ١٠٨٠×٢١٦٠.
const Size kReadySheet = Size(1080, 1736);

/// اللي بيتقص من فوق وتحت كل صفحة قبل التكبير.
///
/// ٩٠ و٥٠ مش أرقام مزاج: قِسنا حدود الحبر في الـ٦٠٤ صفحة كلها، وأعلى حبر
/// في أي صفحة بيبدأ عند ٩٧ بكسل وأوّط حبر بينتهي عند ٢١٠٧. فالقص ده آمن
/// على كل الصفحات ومابياكلش شريط سورة ولا كلمة.
const double kPageCropTop = 90;
const double kPageCropBottom = 50;

/// ارتفاع الصفحة الظاهر بعد القص، من الورقة (٢١٦٠ − ٢٠٠ − ٢٠٠).
const double kVisibleSheetHeight = 2160 - kPageCropTop - kPageCropBottom;

/// قد إيه بيبان من الورقة فوق شريط السورة. ثابت لكل الصفحات، فالشريط بيقع
/// على نفس الإحداثي في الشاشة مهما كان موضعه في الورقة — الصفحات القصيرة
/// في المطبوعة بتتوسّط، فشريطها بيكون واطي، وده اللي بيلخبط التركيب.
const double kBandTopMargin = 40;

/// نافذة القص: مقاس ثابت لكل الصفحات، وموضع مختلف لكل صفحة حسب صندوق حبرها.
///
/// قِسنا صندوق الحبر في الـ٦٠٤ صفحة: أعلى حبر بيبدأ بين ٩٦ و٦٤٠، وأطول حبر
/// ٢٠٠٩ بكسل (الصفحات ٦٠١–٦٠٤). النافذة ١٠٨٠×٢٠٥٠ بتتوسّط على صندوق كل
/// صفحة وتتقص على حدود الورقة، فالمقاس واحد في كل الصفحات (حجم الحرف ما
/// بيتغيّرش) والبياض بينقسم بالتساوي فوق وتحت بدل ما يتكدّس في ناحية.
class MushafCrop {
  MushafCrop._(this.window, this._tops);

  final double window;
  final Map<int, double> _tops;

  static MushafCrop? _cached;

  static Future<MushafCrop> load({AssetBundle? bundle}) async {
    final MushafCrop? cached = _cached;
    if (cached != null) return cached;
    final ByteData data =
        await (bundle ?? rootBundle).load('assets/data/mushaf_crop.json');
    final Map<String, dynamic> json =
        jsonDecode(utf8.decode(data.buffer.asUint8List()))
            as Map<String, dynamic>;
    final Map<String, dynamic> tops =
        (json['tops'] as Map).cast<String, dynamic>();
    return _cached = MushafCrop._(
      (json['window'] as num).toDouble(),
      <int, double>{
        for (final MapEntry<String, dynamic> e in tops.entries)
          int.parse(e.key): (e.value as num).toDouble(),
      },
    );
  }

  /// أعلى النافذة على الورقة (١٠٨٠×٢١٦٠).
  double topFor(int page) => _tops[page] ?? 67;
}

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

/// شريط سورة واحد على الصفحة: أي سورة، وفين بالظبط على الورقة.
class MushafBand {
  const MushafBand({required this.surah, required this.box});

  final int surah;

  /// مستطيل الشريط بالبكسل على ورقة ١٠٨٠×٢١٦٠.
  final Rect box;
}

/// أشرطة السور على الصفحات: مكان كل شريط واسمه.
///
/// الشريط نفسه رسم مجمع الملك فهد (مصحف المدينة، الحجم الكبير)، والاسم من
/// QUL برخصة CC BY 4.0 — الاتنين مسارات، مفيش خط بيتحمّل.
///
/// المواضع **مقيسة من الصفحة نفسها**: الشريط المطبوع في كل صفحة اتحدد
/// مستطيله، فالشريط الجديد بيقع فوقه بالظبط. الصفحات اللي مبتفتحش سورة
/// مالهاش شريط، وصفحة الفاتحة سايبينها زي ما هي.
class MushafBands {
  MushafBands._(this._pages, this._names);

  final Map<int, List<MushafBand>> _pages;
  final Map<int, Rect> _names;

  static const String baseAsset = 'assets/quran/surah_bands/base.webp';

  static String nameAsset(int surah) =>
      'assets/quran/surah_bands/names/n${surah.toString().padLeft(3, '0')}.webp';

  /// ورقة الشريط اللي مستطيلاته محسوبة عليها.
  static const Size slot = Size(988, 125);

  static MushafBands? _cached;

  static Future<MushafBands> load({AssetBundle? bundle}) async {
    final MushafBands? cached = _cached;
    if (cached != null) return cached;
    final ByteData data =
        await (bundle ?? rootBundle).load('assets/data/mushaf_bands.json');
    final Map<String, dynamic> json =
        jsonDecode(utf8.decode(data.buffer.asUint8List()))
            as Map<String, dynamic>;
    final Map<String, dynamic> rawNames =
        (json['names'] as Map).cast<String, dynamic>();
    final Map<int, Rect> names = <int, Rect>{};
    rawNames.forEach((String key, dynamic value) {
      final List<dynamic> r = value as List<dynamic>;
      names[int.parse(key)] = Rect.fromLTWH(
        (r[0] as num).toDouble(),
        (r[1] as num).toDouble(),
        (r[2] as num).toDouble(),
        (r[3] as num).toDouble(),
      );
    });
    final Map<String, dynamic> rawPages =
        (json['pages'] as Map).cast<String, dynamic>();
    final Map<int, List<MushafBand>> pages = <int, List<MushafBand>>{};
    rawPages.forEach((String key, dynamic value) {
      pages[int.parse(key)] = <MushafBand>[
        for (final dynamic b in value as List<dynamic>)
          MushafBand(
            surah: ((b as Map)['surah'] as num).toInt(),
            box: Rect.fromLTWH(
              ((b['box'] as List<dynamic>)[0] as num).toDouble(),
              ((b['box'] as List<dynamic>)[1] as num).toDouble(),
              ((b['box'] as List<dynamic>)[2] as num).toDouble(),
              ((b['box'] as List<dynamic>)[3] as num).toDouble(),
            ),
          ),
      ];
    });
    return _cached = MushafBands._(pages, names);
  }

  List<MushafBand> of(int page) => _pages[page] ?? const <MushafBand>[];

  Rect? nameBox(int surah) => _names[surah];
}

/// إطار الصفحة المطبوع: صورة واحدة بحجم ١٠٨٠×٢٤٠٠، نصها شفاف.
///
/// الإطار متتبَّع من مصحف المدينة الممتازة اللي طبعه مجمع الملك فهد،
/// من مكتبة `quran-ws/quran-assets` (ترخيص المجمع: كل الاستخدام ما عدا
/// الطبع جوه السعودية). حبره هو نفسه اللي في المطبعة — مش مرسوم بأيدينا.
const String kFrameAsset = 'assets/quran/frame/frame_1441_1080x1660.png';

/// الإطار ده إطار طبعة ١٤٤١ بنسبته الحقيقية ١٠٨٠×١٦٦٠ (٠٫٦٥٠٨) — متتبَّع من
/// `MushafMadinaHafsGreen1441HQ.pdf` ص٨، وخانة النص فيه مقيسة من الـSVG:
/// يسار ٦٩، فوق ٧٣، عرض ٩٤٢، ارتفاع ١٥١٤. الإطار القديم كان ١٠٨٠×٢٤٠٠
/// (نسبة ٠٫٤٥) فكان بيسيب نص الصفحة فاضي.
const double kFrameInsetX = 69 / 1080;
const double kFrameInsetY = 73 / 1660;

/// أسماء الأجزاء الثلاثين زي ما الطبع بيكتبها في الهامش.
const List<String> kJuzNames = <String>[
  'الأول', 'الثاني', 'الثالث', 'الرابع', 'الخامس', 'السادس', 'السابع',
  'الثامن', 'التاسع', 'العاشر', 'الحادي عشر', 'الثاني عشر', 'الثالث عشر',
  'الرابع عشر', 'الخامس عشر', 'السادس عشر', 'السابع عشر', 'الثامن عشر',
  'التاسع عشر', 'العشرون', 'الحادي والعشرون', 'الثاني والعشرون',
  'الثالث والعشرون', 'الرابع والعشرون', 'الخامس والعشرون', 'السادس والعشرون',
  'السابع والعشرون', 'الثامن والعشرون', 'التاسع والعشرون', 'الثلاثون',
];

/// الشاشة كلها: صورة الصفحة في نص الشاشة، مسافة فوق = مسافة تحت.
/// ترتيب الحزب بالكلام: «السادس عشر»، «الرابع والثلاثون» — لترويسة الصفحة.
String hizbOrdinal(int n) {
  const List<String> unit = <String>[
    '', 'الأول', 'الثاني', 'الثالث', 'الرابع', 'الخامس', 'السادس', 'السابع',
    'الثامن', 'التاسع', 'العاشر',
  ];
  const List<String> teens = <String>[
    'الحادي عشر', 'الثاني عشر', 'الثالث عشر', 'الرابع عشر', 'الخامس عشر',
    'السادس عشر', 'السابع عشر', 'الثامن عشر', 'التاسع عشر',
  ];
  const List<String> decade = <String>[
    '', '', 'العشرون', 'الثلاثون', 'الأربعون', 'الخمسون', 'الستون',
  ];
  if (n <= 10) return unit[n.clamp(1, 10)];
  if (n < 20) return teens[n - 11];
  if (n % 10 == 0) return decade[(n ~/ 10).clamp(2, 6)];
  return '${unit[n % 10]} و${decade[(n ~/ 10).clamp(2, 6)]}';
}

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
    this.bands = const <MushafBand>[],
    this.bandsIndex,
    this.style = MushafStyle.emerald,
    this.cropTop = 67,
    this.cropWindow = 2050,
    this.plain = false,
    this.highlightRect,
    this.imageSize = const Size(1080, 1609),
    this.plainVariant = false,
  });

  /// مستطيل التظليل بإحداثيات الصورة (بكسل)، بيتحول لنِسَب وقت الرسم.
  /// بيستخدم في الصفحة المطبوعة اللي معندهاش مضلّعات آيات.
  /// النسخة العادية (من غير ألوان تجويد) لو المستخدم قفل التلوين — بتتعرض
  /// بس لو صفحتها اتنزّلت، وإلا الملوّنة بتفضل مكانها.
  final bool plainVariant;

  final Rect? highlightRect;

  /// مقاس الصورة اللي [highlightRect] محسوب عليه.
  final Size imageSize;

  /// الصفحة الجاهزة هي الصفحة: الصورة بتتعرض على قد المساحة، متوسّطة،
  /// ومن غير إطار من عندنا ولا نافذة ولا شريط ولا قص. الوضع ده هو مسار
  /// الشحن لما صور المصدر بقت بتحمل إطارها بنفسها.
  final bool plain;

  /// أعلى نافذة القص على الورقة، وارتفاعها — من `assets/data/mushaf_crop.json`.
  final double cropTop;
  final double cropWindow;

  final int pageNumber;
  final MushafPageMeta meta;
  final Brightness brightness;

  final List<MushafAyahShape> shapes;
  final int? playing;
  final Color? highlight;

  /// صورة الصفحة جاهزة من بره — الاختبارات بتحمّلها من الملف مباشرة،
  /// والتطبيق بيسيبها فاضية عشان يقراها من الأصول.
  final ImageProvider? imageOverride;

  /// أشرطة السور اللي بتتحط فوق الصورة (مكان الشريط المطبوع بالظبط).
  final List<MushafBand> bands;

  /// جدول الأشرطة: منه بياخد مستطيل الاسم جوه الشريط.
  final MushafBands? bandsIndex;

  /// اللغة البصرية: الإطار والشريط وأرضية الشاشة.
  final MushafStyle style;

  bool get _night => brightness == Brightness.dark;

  Color get _paper => _night ? kPagePaperNight : style.paper;

  @override
  Widget build(BuildContext context) {
    if (plain) return _plainPage();
    return ColoredBox(
      color: _paper,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints c) {
            final double w = c.maxWidth;
            // الارتفاع ممكن ييجي غير محدود لو الصفحة اتحطت جوه قائمة؛ من غير
            // السطر ده الإطار بيتحسب على ما لا نهاية والصفحة تختفي.
            final double h = c.hasBoundedHeight
                ? c.maxHeight
                : (MediaQuery.maybeSizeOf(context)?.height.isFinite ?? false)
                    ? MediaQuery.sizeOf(context).height
                    : w * 2.2;
            // نافذة الإطار: نفس نسبة السمك في الصورة، فالإطار بيتحط على
            // المساحة كلها والصفحة جواه بالظبط.
            final double ix = w * kFrameInsetX;
            final double iy = h * kFrameInsetY;
            final Rect window = Rect.fromLTRB(ix, iy, w - ix, h - iy);
            // الورقة بعرض النافذة بعد قص ثابت (٩٠ فوق و٥٠ تحت) — كل صفحة
            // بنفس المقاس ونفس القص، فالشريط بيقع في نفس المكان في الشاشة.
            final double pageH = window.width * cropWindow / kReadySheet.width;
            final double top = window.top + (window.height - pageH) / 2;
            // Stack مع أطفال متمركزين بس بياخد أصغر مقاس لو القيود مرنة،
            // والصفحة تختفي. SizedBox.expand بيثبّت المقاس على المساحة.
            return SizedBox.expand(
              child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                ColoredBox(color: _paper, child: const SizedBox.expand()),
                Positioned.fromRect(
                  rect: window,
                  child: ClipRect(
                    child: Stack(
                      clipBehavior: Clip.hardEdge,
                      children: <Widget>[
                        Positioned(
                          left: 0,
                          top: top - window.top,
                          width: window.width,
                          height: pageH,
                          child: _page(window.width),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: Image.asset(
                      style.frameAsset,
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.medium,
                      gaplessPlayback: true,
                    ),
                  ),
                ),
                if (shapes.isNotEmpty)
                  Positioned.fromRect(
                    rect: window,
                    child: MushafAyahOverlay(
                      shapes: shapes,
                      playing: playing,
                      color: highlight,
                      imageRect: Rect.fromLTWH(
                        0,
                        top - window.top,
                        window.width,
                        pageH,
                      ),
                    ),
                  ),
              ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// الصفحة وحدها: الورقة على قد المساحة مع الحفاظ على نسبتها، في النص،
  /// والمساحة الفاضية فوق وتحت بنفس لون ورق الصفحة. مفيش قص ومفيش تكبير
  /// بيطلع بره الشاشة، فالنسبة المطبوعة بتفضل زي ما هي.
  Widget _plainPage() {
    final Color ground = _night ? kNightPaper : kPagePaper;
    // الترويسة زي المطبوع: صغيرة، خفيفة، أخضر غامق — مش أسود ثقيل.
    final Color ink = _night ? const Color(0xFF8FBFA6) : const Color(0xFF1F5B47);
    final TextStyle label = TextStyle(
      fontFamily: 'Cairo',
      fontSize: 11.5,
      height: 1.0,
      color: ink,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
      decoration: TextDecoration.none,
    );
    return ColoredBox(
      color: ground,
      child: SizedBox.expand(
        child: Column(
          children: <Widget>[
            // الجزء شمال واسم السورة يمين، صغيرين، فوق شريط السورة — زي الطبع.
            // ترويسة المطبوعة فوق الشريط: الحزب ثم الجزء، وبينهم فاصل رفيع،
            // واسم السورة في الطرف التاني — كله من بيانات الصفحة نفسها.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 9, 16, 5),
              child: Row(
                children: <Widget>[
                  // المطبوعة تكتب الجزء بالكلام في اليمين وبس — «الجزء الأول».
                  Flexible(
                    child: Text('الجزء ${hizbOrdinal(meta.juz)}',
                        style: label,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.rtl),
                  ),
                  const SizedBox(width: 12),
                  const Spacer(),
                  Flexible(
                    child: Text(meta.label,
                        style: label,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.rtl),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ClipRect(
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints c) {
                    // الصفحة بتتعرض بمقاس بيطابق مرجع المستخدم: النص بياخد
                    // ٩٤٫٧٪ من عرض الشاشة، وأوله عند ٨٨٪ من العرض من فوق،
                    // والبلاج عند ٢٫١٣٨×العرض. التكبير بيتحسب لكل صفحة من
                    // صندوق نصها الحقيقي (mushaf_crop.json)، فالصفحة الخفيفة
                    // (الفاتحة) بتتكبّر والصفحة المليانة بتفضل زي ما هي —
                    // من غير أي تمديد أو تشويه للحروف.
                    final double w = c.maxWidth;
                    // الهدف المقاس من مرجع المستخدم: النص ٩٤٫٧٪ من العرض
                    // و٠٫٨٢٦ من العرض طولًا. بناخد الأصغر من التكبيرين عشان
                    // الصفحة تفضل بنسبتها (مفيش تمديد) وتوصل لأقرب هدف.
                    // تكبير الصفحة من صندوق نصها الحقيقي: النص بياخد ٩٤٫٧٪
                    // من عرض الشاشة، وأوله عند ٨٧٫٧٪ من العرض من فوق — نفس
                    // أرقام مرجع المستخدم. الصفحة الخفيفة بتتكبّر والمليانة
                    // بتفضل بنسبتها، ومن غير أي تمديد للحروف.
                    // حد أقصى للتكبير: الصفحة كلها لازم تخلص فوق شريط
                    // البلاج السفلي — النص القرآني ما يتغطاش أبدًا.
                    // الورقة كلها بتتحط بنفس المقياس في كل صفحة: عرضها
                    // ٩٤٫٧٪ من الشاشة وارتفاعها ١٫٨٩٤×العرض، من فوق عند
                    // ٣٪ — يعني حجم السطر وشبكة السطور واحدة من أول المصحف
                    // لآخره، ومفيش صفحة بتكبر أو بتصغر عن اللي جنبها.
                    // أوسع صندوق نص في الـ٦٠٤ صفحة ١٠٠٤ بكسل، فالمقياس ده
                    // بيخلي أعرض سطر ٩٤٫٧٪ من عرض الشاشة — ومفيش صفحة
                    // بتطلع بره الشاشة.
                    final double s = (w * 0.947) / 1004;
                    final double imgW = 1080 * s;
                    final double imgH = 2160 * s;
                    final double dx = (w - imgW) / 2;
                    // محاذاة كالمطبوعة: حرف الورقة نفسه بيتحط عند ارتفاع
                    // ثابت، والفراغ اللي فوق أول سطر هو هامش الصفحة المطبوعة
                    // نفسها — مش قيمة بنحسبها. الصفحة المليانة بيبان هامشها
                    // الكبير، وصفحة الشريط بيبان هامشها الصغير، وده اللي
                    // بيعمل اختلاف الموضع بين الصفحات في الطبع. أي محاولة
                    // لتوحيد أول حبر على ارتفاع واحد بتلغي الهامش ده وبتغلط
                    // كل صفحة بمقدار مختلف.
                    final double dy = 0;
                    final double imgLeft = dx;
                    final double imgTop = dy;
                    final Widget img = SizedBox(
                      width: imgW,
                      height: imgH,
                      child: Image(
                        image: imageOverride ??
                            mushafImageProvider(pageNumber,
                                brightness: brightness, plain: plainVariant),
                        fit: BoxFit.fill,
                        alignment: Alignment.topLeft,
                        filterQuality: FilterQuality.medium,
                        gaplessPlayback: true,
                        errorBuilder:
                            (BuildContext context, Object e, StackTrace? s2) {
                          return Center(
                            child: Text(
                              'الصفحة ${arabicNumber(pageNumber)} — الصورة غير موجودة',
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
                    );
                    final Widget body = _night
                        ? ColorFiltered(
                            colorFilter: const ColorFilter.matrix(<double>[
                              kNightDim, 0, 0, 0, 0, //
                              0, kNightDim, 0, 0, 0, //
                              0, 0, kNightDim, 0, 0, //
                              0, 0, 0, 1, 0, //
                            ]),
                            child: img,
                          )
                        : img;
                    return ClipRect(
                      child: Stack(
                        children: <Widget>[
                          Positioned(
                            left: dx,
                            top: dy,
                            width: imgW,
                            height: imgH,
                            child: body,
                          ),
                          // شريط السورة: رسمنا، جوّه الورقة بعرض ٩٤٫٧٪ من
                          // الشاشة وفي نفس مكان الشريط المطبوع — الزوايا
                          // كلها جوه الإطار، مش مقصوصة على الحرف.
                          // الورق بيتغطّى مكان الشريط المطبوع الأول (بعرض
                          // الورقة كله)، وبعدين شريطنا بيتحط جوّه بعرض
                          // ٩٤٫٧٪ — فمفيش أي جزء من المطبوع بيبان.
                          for (final MushafBand band in bands) ...<Widget>[
                            Positioned(
                              left: dx,
                              top: dy + band.box.top * s,
                              width: imgW,
                              height: band.box.height * s,
                              child: ColoredBox(color: _paper),
                            ),
                            Positioned(
                              left: w * 0.0265,
                              top: dy + band.box.top * s,
                              width: w * 0.947,
                              height: band.box.height * s,
                              child: _band(
                                  band, w * 0.947 / MushafBands.slot.width),
                            ),
                          ],
                          if (highlightRect != null)
                            Positioned.fromRect(
                              rect: Rect.fromLTRB(
                                imgLeft + highlightRect!.left * s,
                                imgTop + highlightRect!.top * s,
                                imgLeft + highlightRect!.right * s,
                                imgTop + highlightRect!.bottom * s,
                              ),
                              child: IgnorePointer(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: (highlight ??
                                            const Color(0xFFD4A017))
                                        .withValues(alpha: 0.22),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                              ),
                            ),
                          // رقم الصفحة في كارتوشة الطبع: الصفحة الفردية
                          // يمين والزوجية شمال، زي ما بيتناوب في المطبوعة.
                          Positioned(
                            left: pageNumber.isEven ? w * 0.028 : null,
                            right: pageNumber.isEven ? null : w * 0.028,
                            bottom: w * 0.023,
                            child: _PageCartouche(
                              number: pageNumber,
                              width: w * 0.213,
                              night: _night,
                              sprigRight: pageNumber.isOdd,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _page(double w) {
    final double k = w / kReadySheet.width;
    final double fullH = kReadySheet.height * k;
    // قص ثابت لكل الصفحات: ٩٠ من فوق و٥٠ من تحت. أعلى حبر في أي صفحة من
    // الـ٦٠٤ بيبدأ عند ٩٧ (صفحة ٦٠٤) و٦٤٣ في الفاتحة و٦٢٢ في البقرة و٢٤٧
    // في النور — فمفيش قيمة تخلّي الشريط لازق في كل الصفحات، و٩٠ هي أقصى
    // قص آمن (٧ بكسل فاصل عن أعلى حبر).
    final double top = -cropTop * k;
    return ClipRect(
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: <Widget>[
          Positioned(
            left: 0,
            top: top,
            width: w,
            height: fullH,
            child: Image(
              image: imageOverride ??
                  mushafImageProvider(pageNumber, brightness: brightness),
              fit: BoxFit.fill,
              filterQuality: FilterQuality.medium,
              gaplessPlayback: true,
              // صفحة ناقصة تبان كلام مكتوب، مش ورقة بيضا فاضية.
              errorBuilder: (BuildContext context, Object error, StackTrace? s) {
                return MushafPageMissing(pageNumber: pageNumber);
              },
            ),
          ),
          // شريط السورة: الشريط المطبوع بيتغطّى بلون الورق، وبعده شريط QUL
          // التركوازي الجاهز، وبعده الاسم جوه كارتوشه.
          for (final MushafBand band in bands)
            Positioned(
              left: band.box.left * k,
              top: (band.box.top - cropTop) * k,
              width: band.box.width * k,
              height: band.box.height * k,
              child: _band(band, k),
            ),
        ],
      ),
    );
  }

  /// شريط سورة واحد: خلفية بلون الورق بتغطّي الشريط المطبوع القديم، وبعده
  /// الشريط الجديد، وبعده الاسم جوه كارتوشه.
  Widget _band(MushafBand band, double k) {
    // الشريط نفسه بيتكبّر مع الصفحة، فالاسم لازم يتكبّر بنفس النسبة —
    // من غير كده بيتحسب بوحدات الورقة ويطلع بره الشريط.
    final double s = band.box.width * k / MushafBands.slot.width;
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Positioned.fill(
          child: ColoredBox(color: _paper),
        ),
        // شريط المطبوع نفسه: أرضية سيج فاتحة، إطار أخضر غامق رفيع،
        // أرابيسك بزهور ماجنتا في التلتين، وكارتو شة فاتحة في النص.
        Positioned.fill(
          child: Image.asset(MushafBands.baseAsset, fit: BoxFit.fill),
        ),
        // اسم السورة بلون واحد غامق من خط أسماء السور (غير ملوّن) — مش
        // رسم QUL الملوّن. FittedBox بيمنعه يطلع بره الكارتوش لو الاسم طويل.
        Positioned(
          left: 312.9 * s,
          top: 19.3 * s,
          width: 362.3 * s,
          height: 88.1 * s,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              String.fromCharCode(0xE000 + band.surah),
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: 'SurahName',
                fontSize: 76 * s,
                height: 1.0,
                // حبر الطبع: أسود على الكارتوشة الفاتحة، مقيس من صورة
                // الصفحة اللي بعتها سيد (المتوسط #000000).
                color: const Color(0xFF000000),
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ),
      ],
    );
  }
}



/// كارتوشة رقم الصفحة: حقل عاجي بإطار أخضر مزدوج، وفرع زهري صغير على كل
/// طرف بنفس مفردات شريط السورة، والرقم أخضر في النص — زي بلاج الطبع في
/// مرجع المستخدم، مش شريحة واجهة.
/// كارتوشة رقم الصفحة زي بلاج المطبوعة: حقل فاتح بإطار أخضر مزدوج،
/// عرضها خُمس الصفحة، والرقم أخضر في نصها. مكانها بيتناوب: الفردية يمين
/// والزوجية شمال.
class _PageCartouche extends StatelessWidget {
  const _PageCartouche({
    required this.number,
    required this.width,
    this.night = false,
    this.sprigRight = true,
  });

  final int number;
  final double width;
  final bool night;

  /// الطرف الخارجي: يمين للصفحة الفردية، شمال للزوجية.
  final bool sprigRight;

  @override
  Widget build(BuildContext context) {
    // مقاس كارتوشة الطبع: عرضها ٢٠٫٣٪ من عرض الصفحة، وارتفاع حبرها ٢٫٥٪ من
    // ارتفاع الشاشة — مقيسين من صورة المطبوعة نفسها.
    final double h = width * 0.28;
    // الطرف الخارجي: رأس الورقة المطبوعة — قوس القاعدة والورقة نفسها، مش
    // زخرفة مرسومة. ده مقطع من شريط السورة اللي بنطبعه، والمقاس محسوب على
    // إن خطّي الورقة في المقطع يقعوا بالظبط على خطّي الورقة في الكارتوشة،
    // فالقاعدة بتدخل في القوس في خط واحد.
    final double sprigW = h * (130 / 104);
    final Widget sprig = Transform.flip(
      flipX: !sprigRight,
      child: Image.asset(
        'assets/quran/ornaments/cartouche_sprig.png',
        width: sprigW,
        height: h,
        fit: BoxFit.fill,
        filterQuality: FilterQuality.high,
      ),
    );
    return SizedBox(
      width: width,
      height: h,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: CustomPaint(
              painter: _CartouchePainter(
                night: night,
                openRight: sprigRight,
                openAt: sprigW,
              ),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.only(
                right: sprigRight ? sprigW * 0.92 : 0,
                left: sprigRight ? 0 : sprigW * 0.92,
              ),
              child: Center(
                child: Text(
                  arabicNumber(number),
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: h * 0.44,
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    color: night
                        ? const Color(0xFFCFE3D3)
                        : const Color(0xFF1F5C3A),
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: sprigRight ? 0 : null,
            left: sprigRight ? null : 0,
            top: 0,
            bottom: 0,
            child: sprig,
          ),
        ],
      ),
    );
  }

}

class _CartouchePainter extends CustomPainter {
  const _CartouchePainter({
    this.night = false,
    this.openRight = true,
    this.openAt = 0,
  });

  final bool night;

  /// الطرف المفتوح: بيقفل عليه قوس الورقة المطبوعة بدل ما يتقفل بخط.
  final bool openRight;

  /// مسافة الطرف المفتوح من الحافة.
  final double openAt;

  @override
  void paint(Canvas canvas, Size size) {
    final Color rule =
        night ? const Color(0xFF4E7A5E) : const Color(0xFF1F5C3A);
    final Color field =
        night ? const Color(0xFF16281F) : const Color(0xFFE3EFD9);
    final double h = size.height;
    // خطّا الورقة على ارتفاع القوس اللي في المقطع (٤٫٨٪ و٩٤٫٢٪)، فالخطّ
    // بيدخل في القوس من غير ما يتقطع.
    final double top = h * 0.048;
    final double bot = h * 0.942;
    final double openX = openRight ? size.width - openAt : openAt;
    final double farX = openRight ? 0 : size.width;
    final double r = (bot - top) * 0.34;

    // الورقة نفسها: مستطيل مستدير من الطرف المقفول، مفتوح من ناحية القوس.
    final Path fieldPath = Path()
      ..moveTo(openX, top)
      ..lineTo(farX + (openRight ? r : -r), top)
      ..quadraticBezierTo(farX, top, farX, top + r)
      ..lineTo(farX, bot - r)
      ..quadraticBezierTo(farX, bot, farX + (openRight ? r : -r), bot)
      ..lineTo(openX, bot)
      ..close();
    canvas.drawPath(fieldPath, Paint()..color = field);

    void strokeOpen(double inset, double weight) {
      final double t = top + inset;
      final double b2 = bot - inset;
      final double ox = openRight ? openX : openX;
      final double fx = openRight ? inset : size.width - inset;
      final double rr = (b2 - t) * 0.34;
      final Path p = Path()
        ..moveTo(ox, t)
        ..lineTo(fx + (openRight ? rr : -rr), t)
        ..quadraticBezierTo(fx, t, fx, t + rr)
        ..lineTo(fx, b2 - rr)
        ..quadraticBezierTo(fx, b2, fx + (openRight ? rr : -rr), b2)
        ..lineTo(ox, b2);
      canvas.drawPath(
        p,
        Paint()
          ..color = rule
          ..style = PaintingStyle.stroke
          ..strokeWidth = weight
          ..strokeCap = StrokeCap.round,
      );
    }

    strokeOpen(h * 0.028, h * 0.052);
    strokeOpen(h * 0.115, h * 0.026);
  }

  @override
  bool shouldRepaint(_CartouchePainter oldDelegate) =>
      oldDelegate.night != night ||
      oldDelegate.openRight != openRight ||
      oldDelegate.openAt != openAt;
}

class _PagePlaque extends StatelessWidget {
  const _PagePlaque({required this.number, required this.night});

  final int number;
  final bool night;

  @override
  Widget build(BuildContext context) {
    final Color green =
        night ? const Color(0xFF8FC4A8) : const Color(0xFF1E5A46);
    final Color field = night ? const Color(0xFF16211C) : const Color(0xFFF6F1DF);
    return CustomPaint(
      foregroundPainter: _PlaquePainter(green: green),
      child: Container(
        constraints: const BoxConstraints(minWidth: 96, minHeight: 34),
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 4),
        decoration: BoxDecoration(
          color: field,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: green, width: 1.3),
        ),
        child: Text(
          arabicNumber(number),
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 14,
            height: 1.0,
            fontWeight: FontWeight.w700,
            color: green,
            decoration: TextDecoration.none,
          ),
        ),
      ),
    );
  }
}

/// الإطار المزدوج + الفرع الزهري على الطرفين.
class _PlaquePainter extends CustomPainter {
  _PlaquePainter({required this.green});

  final Color green;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint line = Paint()
      ..color = green
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round;
    // إطار داخلي ثانٍ: الخط المزدوج اللي بيدّي إحساس المطبوع.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(3.2, 3.2, size.width - 6.4, size.height - 6.4),
        const Radius.circular(4),
      ),
      line..strokeWidth = 0.7,
    );

    // فرع زهري على كل طرف: ساق، وريدتان، وبرعم.
    for (final bool left in <bool>[true, false]) {
      final double x0 = left ? 6 : size.width - 6;
      final double dir = left ? 1 : -1;
      final double cy = size.height / 2;
      final Path stem = Path()
        ..moveTo(x0, cy + 7)
        ..quadraticBezierTo(x0 + dir * 7, cy, x0, cy - 7);
      canvas.drawPath(stem, line..strokeWidth = 1.0);

      final Path leaf = Path()
        ..moveTo(x0 + dir * 2.5, cy + 1)
        ..quadraticBezierTo(x0 + dir * 8, cy - 1, x0 + dir * 10.5, cy - 6)
        ..quadraticBezierTo(x0 + dir * 7, cy + 3, x0 + dir * 2.5, cy + 1);
      canvas.drawPath(leaf, line..strokeWidth = 0.8);

      final Path leaf2 = Path()
        ..moveTo(x0 + dir * 2.5, cy - 2)
        ..quadraticBezierTo(x0 + dir * 8, cy + 1, x0 + dir * 10.5, cy + 6)
        ..quadraticBezierTo(x0 + dir * 7, cy - 3, x0 + dir * 2.5, cy - 2);
      canvas.drawPath(leaf2, line..strokeWidth = 0.8);

      canvas.drawCircle(Offset(x0 + dir * 1.6, cy), 1.5, line..strokeWidth = 0.9);
    }
  }

  @override
  bool shouldRepaint(covariant _PlaquePainter oldDelegate) =>
      oldDelegate.green != green;
}


/// صندوق نص الصفحة الحقيقي (بالبكسل في ورقة ١٠٨٠×٢١٦٠)، محسوب مرة واحدة
/// وقت البناء من الصور نفسها ومحفوظ في `assets/data/mushaf_crop.json`.
///
/// منه بنحسب تكبير كل صفحة على حدة: الصفحة الخفيفة (الفاتحة) بتتكبّر لحد ما
/// نصها ياخد ٩٤٫٧٪ من عرض الشاشة زي مرجع المستخدم، والصفحة المليانة بتفضل
/// بنسبتها — من غير تمديد ولا تشويه.
class MushafPageCrop {
  const MushafPageCrop({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  final double left;
  final double top;
  final double right;
  final double bottom;

  double get width => right - left;
  double get height => bottom - top;

  /// أعلى حبر في الصفحة: شريط السورة لو موجود، وإلا أول سطر — منه بتتحسب
  /// محاذاة الصفحة لأعلى.
  static double inkTopOf(int page) {
    final Map<String, dynamic>? pages =
        (_cache?['pages'] as Map?)?.cast<String, dynamic>();
    final Map<String, dynamic>? box =
        (pages?['$page'] as Map?)?.cast<String, dynamic>();
    if (box == null) return 96;
    final List<dynamic>? band = (box['band'] as List<dynamic>?)?.cast<dynamic>();
    final List<dynamic>? text = (box['text'] as List<dynamic>?)?.cast<dynamic>();
    final double bandTop =
        band != null && band.length == 4 ? (band[1] as num).toDouble() : 1e9;
    final double textTop =
        text != null && text.length == 4 ? (text[1] as num).toDouble() : 1e9;
    final double m = math.min(bandTop, textTop);
    return m > 1e8 ? 96 : m;
  }

  static Map<String, dynamic>? _cache;

  /// تحميل الملف مرة واحدة قبل أول رسم.
  static Future<void> load(AssetBundle bundle) async {
    if (_cache != null) return;
    try {
      final String raw =
          await bundle.loadString('assets/data/mushaf_crop.json');
      _cache = (jsonDecode(raw) as Map).cast<String, dynamic>();
      // ignore: avoid_print
      print('MUSHAF_CROP loaded pages=${(_cache!['pages'] as Map?)?.length}');
    } catch (e) {
      // ignore: avoid_print
      print('MUSHAF_CROP load failed: $e');
      _cache = const <String, dynamic>{};
    }
  }

  /// صندوق الصفحة. لو الملف مش محمّل بنرجع صندوقًا آمنًا بيغطي الورقة كلها،
  /// فالصفحة تتعرض زي ما هي بدل ما تختفي.
  static MushafPageCrop of(int page, {required double fallbackWidth}) {
    final Map<String, dynamic>? pages =
        (_cache?['pages'] as Map?)?.cast<String, dynamic>();
    final Map<String, dynamic>? box =
        (pages?['$page'] as Map?)?.cast<String, dynamic>();
    if (box == null) {
      return const MushafPageCrop(left: 60, top: 60, right: 1020, bottom: 2100);
    }
    double d(String k, double fb) {
      final Object? v = box[k];
      return v is num ? v.toDouble() : fb;
    }

    final List<dynamic>? box2 =
        (box['text'] as List<dynamic>?)?.cast<dynamic>();
    if (box2 != null && box2.length == 4) {
      double v(int i) => (box2[i] as num).toDouble();
      return MushafPageCrop(
        left: v(0),
        top: v(1),
        right: v(2),
        bottom: v(3),
      );
    }
    return MushafPageCrop(
      left: d('l', 60),
      top: d('t', 60),
      right: d('r', 1020),
      bottom: d('b', 2100),
    );
  }
}
