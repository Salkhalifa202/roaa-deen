// مصدر صور صفحات المصحف: ٦٠٤ صورة جاهزة، الصورة هي الصفحة.
//
// كل حاجة عن المصدر في مكان واحد: [MushafPageSource]. لما يوصل المصدر
// المرخّص بيتغيّر [pageSource] بس (الملف، الامتداد، المقاس)، ومفيش حاجة
// تانية في العارض بتعرف منين الصورة جاية ولا بحجمها.
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import 'mushaf_page_store.dart';
import '../../core/strings.dart';
import 'dart:math' as math;

import 'mushaf_ayah_overlay.dart';
import 'mushaf_ornament.dart';
import 'mushaf_page_frame.dart';

/// وصف مصدر صور الصفحات: مكانها، صيغتها، ومقاسها الحقيقي.
class MushafPageSource {
  const MushafPageSource({
    required this.directory,
    required this.extension,
    required this.width,
    required this.height,
  });

  /// مجلد الصور، نسبي من جذر الأصول.
  final String directory;

  /// صيغة الملف من غير نقطة: `png` أو `webp`.
  final String extension;

  /// مقاس الصفحة الحقيقي بالبكسل، زي ما المصدر بيقول.
  final int width;
  final int height;

  /// نسبة العرض للارتفاع، وهي اللي بتحكم شكل الصفحة على الشاشة.
  double get aspectRatio => width / height;

  /// مسار صفحة واحدة. الشكل: `<المجلد>/p<رقم بثلاث خانات>.<الصيغة>`.
  ///
  /// [withExtension] بيتغيّر لو الصيغة اتغيّرت لصفحة معيّنة (webp أصغر).
  String pathFor(int pageNumber, {String? withExtension}) {
    assert(pageNumber >= firstPage && pageNumber <= lastPage,
        'رقم صفحة خارج ١..٦٠٤');
    final String ext = withExtension ?? extension;
    return '$directory/p${pageNumber.toString().padLeft(3, '0')}.$ext';
  }
}

/// أول وآخر صفحة في المصحف.
const int firstPage = 1;
const int lastPage = 604;

/// المصدر الحالي: صفحات مجمع الملك فهد الجاهزة من `QuranHub/quran-pages-images`
/// (`kfgqpc/hafs-wasat`، رخصة Unlicense).
///
/// الورق والإطار والزخرفة وأرقام الآيات وتلوين التجويد كلهم جوه الصورة
/// نفسها، فالصفحة بتتعرض زي ما هي — من غير إطار من عندنا ولا نافذة ولا
/// شريط ولا أي رسم فوقها.
const MushafPageSource pageSource = MushafPageSource(
  directory: 'assets/quran-pages-tajweed/light',
  extension: 'png',
  width: 1080,
  height: 2160,
);

/// الوضع الليلي: نفس الصفحة المطبوعة. الورق ورق، والغامق في الشاشة حوالين
/// الورقة بس — مفيش نسخة غامقة من الصفحة، لأن قلب الألوان بيضيّع التجويد.
const MushafPageSource nightPageSource = MushafPageSource(
  directory: 'assets/quran-pages-tajweed/light',
  extension: 'png',
  width: 1080,
  height: 2160,
);

/// لون ورق الصفحة المطبوعة، مقيس من الصور نفسها: أكتر لون متكرر في الـ٦٠٤
/// صفحة هو `#F8F8F8`. الشاشة بتصبغ اللي حوالين الصورة بنفس اللون ده، فالصفحة
/// بتدوب في الشاشة واللي بيتشاف هو الإطار، مش مستطيل صورة.
const Color kPagePaper = Color(0xFFFFFFFF);

/// معامل التعتيم في الوضع الليلي: بيتضرب في الصفحة كلها — الورق والحبر
/// والتجويد — بنفس الرقم، فالعلاقة بين الألوان بتفضل زي ما هي. مش قلب ألوان:
/// القلب بيحوّل أحمر التجويد سماوي والأخضر أرجواني.
const double kNightDim = 0.42;

/// الورق بعد التعتيم، وهو أرضية الشاشة في الوضع الليلي.
Color get kNightPaper => Color.fromARGB(
      255,
      (kPagePaper.r * 255 * kNightDim).round(),
      (kPagePaper.g * 255 * kNightDim).round(),
      (kPagePaper.b * 255 * kNightDim).round(),
    );

/// الصورة هي الصفحة بكل حاجة: إطارها وورقها وتذييلها المطبوع. لما تكون
/// `true` الشاشة بتحط الصورة وخلاص — مفيش إطار من عندنا ولا شريط ولا سطر
/// تذييل من عندنا، لأن الصفحة المطبوعة فيها كل ده.
const bool kPlainMushafPage = true;

/// نسبة عرض الصفحة لطولها في الأصل — الإصدار الجديد ورقة واحدة لكل
/// الصفحات: ١٠٨٠×٢١٦٠ (نسبة ٢٫٠)، والقصيرة بتتوسّط على نفس الورقة.
const double kPageAspect = 2160 / 1080;

/// نسبة صفحة بعينها. صفحتا ١ و٢ (الفاتحة وبداية البقرة) في المجموعة داخل
/// إطار مطبوع، فقصّهن على خانة النص بيدّي مقاس مختلف (١٠٨٠×١٤٨٠).
double pageAspect(int pageNumber) => kPageAspect;

/// معامل التمدد الرأسي للصفحة على الشاشة.
///
/// مرجع سيد (تطبيق quran.com) بيعرض ١٥ سطر على ارتفاع الشاشة كلها تقريبًا:
/// ٢١٢٤ بكسل على عرض ١٠٨٠، وده ١٫٣٢ مرة طول صورتنا بنفس العرض. التمدد
/// ثابت لكل الصفحات فالنسب بين الصفحات ما بتتغيّرش، والصفحة القصيرة بتفضل
/// قصيرة زي مرجعه.
// مفيش تمدد: الصفحة بتتعرض بنسبتها المطبوعة بالظبط (contain)، وأي فرق
// في الارتفاع بيتفضّى بلون ورق الصفحة — مش بتمديد بيقص الهوامش.
const double kPageStretch = 1.0;

/// هل الصور موجودة ومضاف إليها مسار في `pubspec.yaml`؟
const bool pageImagesAvailable = true;

/// مصدر الصفحة حسب وضع الشاشة.
MushafPageSource sourceFor(Brightness brightness) =>
    brightness == Brightness.dark ? nightPageSource : pageSource;

/// مسار صورة صفحة واحدة. [extension] بيتغيّر لو الصيغة مختلفة عن المصدر.
String imagePathFor(
  int pageNumber, {
  String? extension,
  Brightness brightness = Brightness.light,
}) =>
    sourceFor(brightness).pathFor(pageNumber, withExtension: extension);

/// مزوّد صورة الصفحة: من الجهاز لو متنزّلة، وإلا العيّنة المضمّنة، وإلا
/// مسار الأصول اللي بيفشل فيعرض [MushafPageMissing] برسالة وزرار تنزيل.
ImageProvider mushafImageProvider(
  int pageNumber, {
  Brightness brightness = Brightness.light,
  bool plain = false,
}) {
  if (plain) {
    // النسخة العادية لو اتنزّلت. لو لسه، بيفضل على الملوّنة — مفيش شاشة
    // بيضا في نص القراءة.
    final String? plainFile = MushafPageStore.fileFor(pageNumber, plain: true);
    if (plainFile != null) return FileImage(File(plainFile));
    if (MushafPageStore.samplePages.contains(pageNumber)) {
      return AssetImage(MushafPageStore.plainSampleAsset(pageNumber));
    }
  }
  final String? file = MushafPageStore.fileFor(pageNumber);
  if (file != null) return FileImage(File(file));
  if (MushafPageStore.samplePages.contains(pageNumber)) {
    return AssetImage(MushafPageStore.sampleAsset(pageNumber));
  }
  return AssetImage(imagePathFor(pageNumber, brightness: brightness));
}

/// الحالة اللي المستخدم بيشوفها لما صفحة مش متنزّلة: سبب واضح، وتقدّم
/// التنزيل، وزرار إعادة محاولة لو فشل. مش شاشة فاضية.
class MushafPageMissing extends StatelessWidget {
  const MushafPageMissing({super.key, required this.pageNumber});

  final int pageNumber;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ValueListenableBuilder<MushafPagesState>(
      valueListenable: MushafPageStore.state,
      builder: (BuildContext context, MushafPagesState state, _) {
        final bool busy = state == MushafPagesState.downloading;
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                Icons.download_for_offline_outlined,
                size: 30,
                color: theme.colorScheme.secondary,
              ),
              const SizedBox(height: 8),
              Text(
                S.mushafPagesMissing,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
              Text(
                '${S.mushafPagesProgress} '
                '${arabicNumber(MushafPageStore.downloaded.value)} / ٦٠٤',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (busy) ...<Widget>[
                const SizedBox(height: 10),
                ValueListenableBuilder<double>(
                  valueListenable: MushafPageStore.progress,
                  builder: (BuildContext context, double value, _) =>
                      LinearProgressIndicator(value: value == 0 ? null : value),
                ),
              ] else ...<Widget>[
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: MushafPageStore.downloadAll,
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: Text(
                    state == MushafPagesState.failed
                        ? S.mushafPagesRetry
                        : S.mushafPagesDownload,
                  ),
                ),
                if (state == MushafPagesState.failed &&
                    MushafPageStore.error.value != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      MushafPageStore.error.value!,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// ورق الصفحة الجاهزة: أبيض في النهار، `#0D0F12` في الليل — نفس لون الورقة
/// اللي جوه الصورة، فالحد بين الصورة والشاشة مش باين.
const Color kPagePaperDay = Color(0xFFFFFFFF);
const Color kPagePaperNight = Color(0xFF0D0F12);

/// نسبة عرض الصفحة لارتفاعها، من المصدر نفسه.
double get pageAspectRatio => pageSource.aspectRatio;

/// عارض صفحة واحدة: الصورة، وورق تحتها، ومؤشّر تحميل لحد ما تظهر، ورسالة
/// واضحة لو الصورة ناقصة. مفيش لحظة شاشة بيضا في أي حالة.
///
/// الصور بتيجي **حبر على خلفية شفافة**، فلو الورق مش مرسوم تحتها الصفحة
/// هتبان على سواد. الورق بيتغيّر مع الوضع الليلي عن طريق [paper].
class MushafPageImage extends StatelessWidget {
  const MushafPageImage({
    super.key,
    required this.pageNumber,
    this.paper,
    this.aspectRatio,
    this.tone,
    this.path,
  });

  final int pageNumber;

  /// مسار صورة بعينها بدل مسار المصدر. للاختبار بس (مسار مش موجود).
  @visibleForTesting
  final String? path;

  /// وضع الصفحة: الورق الأخضر بيتحوّل لورق الوضع بمصفوفة ألوان وقت العرض.
  final MushafTone? tone;

  /// لون الورق اللي بيتحط تحت الصورة الشفافة.
  final Color? paper;

  /// لو مش موجود، بيتاخد من المصدر.
  final double? aspectRatio;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color gold = theme.colorScheme.secondary;
    final Color sheet = paper ?? theme.colorScheme.surface;
    return Center(
      child: AspectRatio(
        aspectRatio: aspectRatio ?? pageSource.aspectRatio,
        child: DecoratedBox(
          // الورق دايمًا تحت الصورة، حتى وهي لسه بتتحمّل.
          decoration: BoxDecoration(
            color: sheet,
            border: Border.all(color: gold.withValues(alpha: 0.18)),
          ),
          child: _toned(
            Image(
              image: path != null
                  ? AssetImage(path!)
                  : mushafImageProvider(pageNumber),
              fit: BoxFit.contain,
            // الصفحة الجديدة تتحل محل القديمة من غير وميض بين الاتنين.
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
            frameBuilder: (
              BuildContext context,
              Widget child,
              int? frame,
              bool wasSynchronouslyLoaded,
            ) {
              if (wasSynchronouslyLoaded || frame != null) return child;
              return _Loading(
                theme: theme,
                gold: gold,
                pageNumber: pageNumber,
              );
            },
              errorBuilder:
                  (BuildContext context, Object error, StackTrace? stack) {
                return _Missing(
                  theme: theme,
                  gold: gold,
                  pageNumber: pageNumber,
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// الصورة بفلتر الوضع، من غير ما يتأثر ورق الشاشة حوالين الصفحة.
  Widget _toned(Widget image) {
    final MushafTone? t = tone;
    if (t == null) return image;
    // الصورة RGB=0 وكل المعلومات في الـalpha، فـsrcIn بيلوّن الحبر ويسيب
    // الشفافية ونعومة الحواف زي ما هي.
    return ColorFiltered(
      colorFilter: MushafToneMatrix.inkFilter(t),
      child: image,
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading({
    required this.theme,
    required this.gold,
    required this.pageNumber,
  });

  final ThemeData theme;
  final Color gold;
  final int pageNumber;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2, color: gold),
          ),
          const SizedBox(height: 10),
          Text(
            '${S.quranPage} ${arabicNumber(pageNumber)}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: gold.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

class _Missing extends StatelessWidget {
  const _Missing({
    required this.theme,
    required this.gold,
    required this.pageNumber,
  });

  final ThemeData theme;
  final Color gold;
  final int pageNumber;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.image_not_supported_outlined, size: 26, color: gold),
          const SizedBox(height: 8),
          Text(
            '${S.quranPage} ${arabicNumber(pageNumber)} — الصورة غير موجودة',
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// تحميل مسبق للصفحة واللي قبلها واللي بعدها بس.
///
/// الباقي بيتحمّل عند الطلب، فالذاكرة ما بتتملاش بـ٦٠٤ صورة مرة واحدة.
Future<void> precacheMushafPages(BuildContext context, int pageNumber) async {
  if (!pageImagesAvailable) return;
  for (final int page in <int>[
    pageNumber - 1,
    pageNumber,
    pageNumber + 1,
  ]) {
    if (page < firstPage || page > lastPage) continue;
    await precacheImage(
      mushafImageProvider(page),
      context,
      onError: (Object error, StackTrace? stack) {},
    );
  }
}

/// ألوان ورق الصفحة: نهاري وليلي. الورق اللي بيتحط تحت الصورة الشفافة.
class MushafPaper {
  const MushafPaper._();

  static const Color day = MushafPalette.cream;
  static const Color night = Color(0xFF14181A);

  static Color of(Brightness brightness) =>
      brightness == Brightness.dark ? night : day;
}


/// صفحة بمقاسها الحقيقي: الصورة بتتكبّر وتتحرّك بحيث **كتلة الحبر** تملأ
/// نسبة [fill] من المساحة المتاحة، مش الصورة كلها. هامش الصورة الفاضي
/// بيطلع بره، فالبرواز بيبقى حوالين النص نفسه.
///
/// المضلّعات بنسب من الصورة، فبنتحسب نفس التحويل ونبعته للتظليل، عشان
/// التظليل يفضل على الآية الصح بعد التكبير.
class MushafInkPage extends StatelessWidget {
  const MushafInkPage({
    super.key,
    required this.pageNumber,
    required this.inkBox,
    this.tone,
    this.paper,
    this.fill = 0.92,
    this.shapes = const <MushafAyahShape>[],
    this.playing,
    this.highlight,
  });

  final int pageNumber;

  /// حدود الحبر في الصورة، بنسب ٠..١.
  final Rect inkBox;

  final MushafTone? tone;
  final Color? paper;

  /// نسبة المساحة اللي كتلة النص بتاخدها.
  final double fill;

  final List<MushafAyahShape> shapes;
  final int? playing;
  final Color? highlight;

  @override
  Widget build(BuildContext context) {
    final Color sheet = paper ?? Theme.of(context).colorScheme.surface;
    return ColoredBox(
      color: sheet,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints c) {
          final double pad = (1 - fill) / 2;
          final Rect target = Rect.fromLTWH(
            c.maxWidth * pad,
            c.maxHeight * pad,
            c.maxWidth * fill,
            c.maxHeight * fill,
          );
          final double baseW = pageSource.width.toDouble();
          final double baseH = pageSource.height.toDouble();
          final double k = math.min(
            target.width / (inkBox.width * baseW),
            target.height / (inkBox.height * baseH),
          );
          final double imgW = baseW * k;
          final double imgH = baseH * k;
          final double dx = target.center.dx - inkBox.center.dx * imgW;
          final double dy = target.center.dy - inkBox.center.dy * imgH;
          final Rect imageRect = Rect.fromLTWH(dx, dy, imgW, imgH);
          final Widget image = Image(
            image: mushafImageProvider(pageNumber),
            fit: BoxFit.fill,
            filterQuality: FilterQuality.medium,
          );
          final MushafTone? t = tone;
          // بنقصّ على مستطيل الـ92% نفسه: هامش الصورة وسطر اسم السورة
          // القديم بيطلعوا بره، فالبرواز بيبقى حوالين كتلة النص.
          return Stack(
            children: <Widget>[
              Positioned(
                left: target.left,
                top: target.top,
                width: target.width,
                height: target.height,
                child: ClipRect(
                  child: Stack(
                    clipBehavior: Clip.hardEdge,
                    children: <Widget>[
                      Positioned(
                        left: dx - target.left,
                        top: dy - target.top,
                        width: imgW,
                        height: imgH,
                        child: t == null
                            ? image
                            : ColorFiltered(
                                colorFilter: MushafToneMatrix.inkFilter(t),
                                child: image,
                              ),
                      ),
                      if (shapes.isNotEmpty)
                        Positioned.fill(
                          child: MushafAyahOverlay(
                            shapes: shapes,
                            playing: playing,
                            color: highlight,
                            imageRect: imageRect.shift(-target.topLeft),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

