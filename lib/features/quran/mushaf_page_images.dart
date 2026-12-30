// مصدر صور صفحات المصحف: ٦٠٤ صورة جاهزة، الصورة هي الصفحة.
//
// المكان الوحيد اللي بيتغيّر لما المصدر يوصل هو imagePathFor وpageImageRoot
// وpageAspectRatio وpageImagesAvailable. مفيش أي حاجة تانية في العارض
// بتعرف منين الصورة جاية.
import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import '../../core/strings.dart';
import 'mushaf_ornament.dart';

/// جذر مسار الصور داخل الأصول.
const String pageImageRoot = 'assets/quran/pages';

/// مقاس الصفحة: العرض ÷ الارتفاع. بيتغيّر مع المصدر.
///
/// ٠٫٦٣ قريب من نسب المصاحف المطبوعة (صفحة أطول من عرضها بحوالي ١٫٦).
const double pageAspectRatio = 0.63;

/// أول وآخر صفحة في المصحف.
const int firstPage = 1;
const int lastPage = 604;

/// هل الصور موجودة ومضاف إليها مسار في `pubspec.yaml`؟
///
/// **لحد ما المصدر المرخّص يوصل، دي `false`**، وشاشة القراءة بتفضل على
/// الرسم من النص. لما الصور تتضاف، اقلبها `true` وخلاص.
const bool pageImagesAvailable = false;

/// مسار صورة صفحة واحدة. الدالة الوحيدة اللي بتعرف شكل أسماء الملفات.
String imagePathFor(int pageNumber) {
  assert(pageNumber >= firstPage && pageNumber <= lastPage,
      'رقم صفحة خارج ١..٦٠٤');
  return '$pageImageRoot/p${pageNumber.toString().padLeft(3, '0')}.png';
}

/// عارض صفحة واحدة: الصورة، ومؤشّر تحميل لحد ما تظهر، ورسالة واضحة لو
/// الصورة ناقصة. مفيش لحظة شاشة بيضا في أي حالة.
class MushafPageImage extends StatelessWidget {
  const MushafPageImage({
    super.key,
    required this.pageNumber,
    this.aspectRatio = pageAspectRatio,
  });

  final int pageNumber;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color gold = theme.colorScheme.secondary;
    return Center(
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: Image.asset(
          imagePathFor(pageNumber),
          fit: BoxFit.contain,
          // الصفحة الجديدة تتحل محل القديمة من غير وميض أبيض بين الاتنين.
          gaplessPlayback: true,
          filterQuality: FilterQuality.medium,
          frameBuilder: (
            BuildContext context,
            Widget child,
            int? frame,
            bool wasSynchronouslyLoaded,
          ) {
            if (wasSynchronouslyLoaded || frame != null) return child;
            return _Loading(theme: theme, gold: gold, pageNumber: pageNumber);
          },
          errorBuilder: (BuildContext context, Object error, StackTrace? stack) {
            return _Missing(theme: theme, gold: gold, pageNumber: pageNumber);
          },
        ),
      ),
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
    return DecoratedBox(
      decoration: BoxDecoration(
        color: MushafPalette.cream,
        border: Border.all(color: gold.withValues(alpha: 0.25)),
      ),
      child: Center(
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
    return DecoratedBox(
      decoration: BoxDecoration(
        color: MushafPalette.cream,
        border: Border.all(color: gold.withValues(alpha: 0.35)),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.image_not_supported_outlined, size: 26, color: gold),
            const SizedBox(height: 8),
            Text(
              '${S.quranPage} ${arabicNumber(pageNumber)} — الصورة مش موجودة',
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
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
      AssetImage(imagePathFor(page)),
      context,
      onError: (Object error, StackTrace? stack) {},
    );
  }
}
