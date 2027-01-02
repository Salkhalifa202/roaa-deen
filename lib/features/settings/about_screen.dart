// شاشة «عن التطبيق»: نافذة على الطراز الملكي — العلامة، سطر أن التطبيق
// مجاني وغير ربحي، وصف قصير، التواصل، ثم شكر وتقدير بمصادر كل شيء جوّه
// التطبيق.
//
// القايمة هنا هي اللي المستخدم بيقراها، ونص التراخيص الحرفي (MIT وغيره) في
// [LegalNoticesScreen] — الاتنين مش بديل عن بعض، والزرار اللي تحت القايمة
// بيفتح النص الكامل.
//
// قاعدة القايمة: مفيش سطر لمصدر مش مستخدم في التطبيق، ومفيش مصدر مستخدم من
// غير سطر. المصدر اللي مش متأكدين من دوره بيتسجّل هنا كمان، والتحفّظ بيتكتب
// في التقرير مش في وش المستخدم.
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/arabic_digits.dart';
import '../../core/brand.dart';
import '../../core/strings.dart';
import '../../theme/app_theme.dart';
import '../../theme/royal_ornament.dart';
import '../../widgets/brand_mark.dart';
import 'legal_notices_screen.dart';

/// مصدر واحد في قائمة الشكر: الاسم، اللي بيقدّمه، النطاق، وأي نص اعتماد
/// المصدر بيطلب صيغته بالنص.
class AboutCredit {
  const AboutCredit(
    this.name,
    this.role, {
    this.domain,
    this.note,
    this.latinName = false,
  });

  final String name;

  /// اللي المصدر ده قدّمه للتطبيق — بيانات أو رسم أو خط.
  final String role;

  /// النطاق اللاتيني، بيتعرض تحت الاسم ومش بيتترجم.
  final String? domain;

  /// نص الاعتماد الكامل لما المصدر بيطلب صيغة معيّنة.
  final String? note;

  /// الاسم لاتيني ومفيش له كتابة عربية في المستودع، فبيتعرض بوزن النطاقات
  /// اللاتينية التانية عشان ما يتقريش كعنوان وسط أسماء عربية.
  final bool latinName;
}

/// حساب تواصل اجتماعي. السطر في الشاشة بيظهر لوحده لما القايمة يبقى فيها
/// حاجة، فأي حساب جديد بيتضاف هنا وبس.
class AboutSocial {
  const AboutSocial(this.label, this.icon, this.url);

  final String label;
  final IconData icon;
  final String url;
}

/// الحساب الوحيد اللي التطبيق بيعرفه فعلاً: قناة قصص رُؤى على يوتيوب،
/// وهي نفسها اللي مكتوبة في [Brand.youtubeUrl] والرئيسية بتفتحها.
const List<AboutSocial> kAboutSocial = <AboutSocial>[
  AboutSocial(
    Brand.storiesTitle,
    Icons.play_circle_outline_rounded,
    Brand.youtubeUrl,
  ),
];

/// المصادر اللي التطبيق بيستخدمها فعلاً، وكل واحد بنسبته.
///
/// راجع docs/asset-sources.md وassets/data/credits_legal.txt قبل أي تعديل:
/// أي سطر هنا لازم يكون ليه أثر في الكود أو في الأصول، وأي مصدر مستخدم
/// لازم يكون ليه سطر.
const List<AboutCredit> kAboutCredits = <AboutCredit>[
  // النص ده معتمد من مجمع الملك فهد بالنص، ومينفعش يتغيّر أو يتقصّر.
  AboutCredit(
    'مجمع الملك فهد لطباعة المصحف الشريف',
    'صفحات المصحف وخطوطه',
    domain: 'qurancomplex.gov.sa',
    note: 'مصحف المدينة النبوية، من إنتاج مجمع الملك فهد لطباعة المصحف الشريف '
        'بالمدينة المنورة، وقد اعتمد المجمع نشر نسخته الرقمية لجميع المسلمين '
        'ليُستفاد منها في التطبيقات الحاسوبية.',
  ),
  AboutCredit(
    'مكتبة القرآن الشاملة (QUL)',
    'أشرطة السور وخطوط التجويد، رخصة المشاع الإبداعي — نسب المصنَّف ٤٫٠',
    domain: 'qul.tarteel.ai',
    note: 'رسوم أسماء السور: Naveed Ahmad & Muath Ahmed Ibn-Hassan، تُعرض '
        'كما هي دون تعديل.',
  ),
  // نسخة التجويد الملوّنة من خطوط الجيل الرابع. السطر ده موجود في الشاشة قبل كده،
  // وسجل الأصول بيسند الخطوط نفسها لمكتبة القرآن الشاملة؛ دوره لسه محتاج
  // تأكيد من صاحب التطبيق.
  AboutCredit(
    'Ayman Siddiqui',
    'نسخة التجويد الملوّنة من خطوط الجيل الرابع، على رسم مجمع الملك فهد '
        'ومخطط ألوان دار المعرفة',
    latinName: true,
  ),
  AboutCredit(
    'Quran.com',
    'النص والتفسير والتلاوات',
    domain: 'quran.com',
  ),
  AboutCredit(
    'مركز تفسير للدراسات القرآنية',
    '«المختصر في التفسير»',
    domain: 'tafsir.net',
  ),
  AboutCredit(
    'مشروع تنزيل',
    'النص العثماني وبيانات الصفحات، رخصة المشاع الإبداعي — نسب المصنَّف ٣٫٠',
    domain: 'tanzil.net',
  ),
  AboutCredit(
    'MP3Quran',
    'التلاوات الصوتية، تُبثّ من خوادمه ولا تُضمَّن في التطبيق',
    domain: 'mp3quran.net',
  ),
  AboutCredit(
    'حصن المسلم',
    'الأذكار، رخصة MIT',
    domain: 'github.com/asellam/HisnElMuslim',
  ),
  AboutCredit(
    'المكتبة الشاملة',
    'نصوص الحديث وطبعاته',
    domain: 'shamela.ws',
  ),
  AboutCredit(
    'quran-mutashabihat',
    'بيانات المتشابهات، ملك عام',
    domain: 'github.com/ahmadjz/quran-mutashabihat',
  ),
  AboutCredit(
    'Google Fonts',
    'خطوط الواجهة والنصوص، رخصة OFL',
    domain: 'fonts.google.com',
  ),
];

/// حجاب النافذة: أسود العلامة نفسه بشفافية، مش الأسود الافتراضي.
const Color kAboutScrim = Color(0xB30B0B0C);

/// يفتح «عن التطبيق» كنافذة فوق الشاشة اللي المستخدم واقف عليها.
Future<void> showAboutSheet(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierColor: kAboutScrim,
    builder: (BuildContext context) => const AboutCard(),
  );
}

/// الكارت نفسه: ورق كريمي بحدّ ذهبي رفيع وأركان مزخرفة، زي باقي كروت
/// التطبيق — نفس نصف القطر (٢٠) ونفس سُمك الحدّ (٠٫٩).
class AboutCard extends StatelessWidget {
  const AboutCard({super.key});

  @override
  Widget build(BuildContext context) {
    final bool dark = RoyalPalette.isDark(context);
    final Color gold = RoyalPalette.goldFor(context);
    final BorderRadius shape = BorderRadius.circular(20);
    return Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 30),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: dark ? Brand.inkSurface : RoyalPalette.paper,
            borderRadius: shape,
            border: Border.all(
              color: gold.withValues(alpha: dark ? 0.42 : 0.32),
              width: 0.9,
            ),
          ),
          child: ClipRRect(
            borderRadius: shape,
            child: CustomPaint(
              foregroundPainter: RoyalCornersPainter(
                color: gold.withValues(alpha: 0.38),
                inset: 6,
                arm: 14,
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  _AboutHeader(),
                  Flexible(child: _AboutBody()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// العنوان وزرّ الإغلاق وفاصل ذهبي — نفس لغة شريط الشاشات في التطبيق.
class _AboutHeader extends StatelessWidget {
  const _AboutHeader();

  @override
  Widget build(BuildContext context) {
    final Color muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 8, 6, 0),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              // زرّ الإغلاق على اليمين، زي كل شاشات التطبيق: أول عنصر في صف
              // RTL بيقع على اليمين. والمربّع الفاضي على الشمال بنفس العرض
              // (٤٨) عشان العنوان يفضل في نص الكارت بالظبط.
              IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.close_rounded, size: 20),
                color: muted,
                tooltip: S.close,
              ),
              const Expanded(
                child: RoyalCartouche(title: S.about, fontSize: 19),
              ),
              const SizedBox(width: 48),
            ],
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 0),
            child: RoyalRule(height: 10),
          ),
        ],
      ),
    );
  }
}

/// المحتوى. نفسه في النافذة وفي الصفحة، عشان يبقى شكل واحد ونسخة واحدة.
class _AboutBody extends StatelessWidget {
  const _AboutBody();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final Color muted = theme.colorScheme.onSurfaceVariant;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 22),
      children: <Widget>[
        Center(child: BrandMark(size: 84)),
        const SizedBox(height: 10),
        Text(
          Brand.appNameAr,
          textAlign: TextAlign.center,
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          S.aboutFreeLine,
          textAlign: TextAlign.center,
          style: textTheme.labelMedium?.copyWith(color: muted),
        ),
        const SizedBox(height: 16),
        // الوصف في لوحة ورق أغمق درجة من الكارت، زي بطاقة الوصف في المرجع.
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            // لوحة الوصف بتتنسّخ من [RoyalCard]: نفس سطح الكروت (أبيض في
            // النهاري، وأفتح درجة من الكارت في الليلي) ونفس الحدّ الذهبي
            // الرفيع — من غير الحدّ بتتقري فتحة في الكارت مش لوحة.
            color: RoyalPalette.isDark(context)
                ? theme.colorScheme.surfaceContainerHighest
                : theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: RoyalPalette.goldFor(context)
                  .withValues(alpha: RoyalPalette.isDark(context) ? 0.42 : 0.32),
              width: 0.9,
            ),
          ),
          child: Text(
            S.aboutIntro,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              height: AppTypography.longTextHeight,
            ),
          ),
        ),
        const SizedBox(height: 18),
        const _SectionLabel(S.aboutContactTitle),
        Text(
          S.aboutContactHint,
          textAlign: TextAlign.center,
          style: textTheme.labelMedium?.copyWith(color: muted, height: 1.6),
        ),
        const SizedBox(height: 10),
        Center(
          child: OutlinedButton.icon(
            onPressed: () async {
              await launchUrl(
                Uri(scheme: 'mailto', path: Brand.supportEmail),
                mode: LaunchMode.externalApplication,
              );
            },
            icon: const Icon(Icons.mail_outline_rounded, size: 18),
            label: Text(
              Brand.supportEmail,
              textDirection: TextDirection.ltr,
              style: textTheme.labelMedium,
            ),
          ),
        ),
        if (kAboutSocial.isNotEmpty) ...<Widget>[
          const SizedBox(height: 18),
          const _SectionLabel(S.aboutSocialTitle),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              for (final AboutSocial social in kAboutSocial)
                _SocialTile(social: social),
            ],
          ),
        ],
        const SizedBox(height: 20),
        const _SectionLabel(S.aboutThanksTitle),
        for (final AboutCredit credit in kAboutCredits)
          _CreditRow(credit: credit),
        const SizedBox(height: 4),
        Text(
          S.aboutCreditsNote,
          textAlign: TextAlign.center,
          style: textTheme.labelMedium?.copyWith(color: muted),
        ),
        const SizedBox(height: 12),
        const RoyalRule(height: 10),
        const SizedBox(height: 4),
        Center(
          child: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => Scaffold(
                  appBar: royalAppBar(context, title: S.legalTitle),
                  body: const LegalNoticesScreen(),
                ),
              ),
            ),
            child: const Text(S.aboutLegalLink),
          ),
        ),
        const _AboutVersion(),
      ],
    );
  }
}

/// سطر مصدر: اسم عربي، وبعده اللي قدّمه، وبعده النطاق اللاتيني، ومعه
/// علامة معيّنة لو المصدر طالب صيغة اعتماد.
class _CreditRow extends StatelessWidget {
  const _CreditRow({required this.credit});

  final AboutCredit credit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final Color muted = theme.colorScheme.onSurfaceVariant;
    final Color gold = RoyalPalette.goldFor(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.only(top: 8, left: 8),
            child: _GoldDiamond(),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  credit.name,
                  textAlign: TextAlign.start,
                  style: credit.latinName
                      ? textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w500,
                        )
                      : textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                ),
                const SizedBox(height: 2),
                Text(
                  credit.role,
                  textAlign: TextAlign.start,
                  style: textTheme.labelSmall?.copyWith(
                    color: muted,
                    height: 1.6,
                  ),
                ),
                if (credit.note != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      credit.note!,
                      textAlign: TextAlign.start,
                      style: textTheme.labelSmall?.copyWith(
                        color: muted.withValues(alpha: 0.8),
                        height: 1.6,
                      ),
                    ),
                  ),
                if (credit.domain != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        credit.domain!,
                        textDirection: TextDirection.ltr,
                        style: textTheme.labelSmall?.copyWith(color: gold),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// مربّع ذهبي بحرف الحساب، بحدّ رفيع زي باقي عناصر الواجهة.
class _SocialTile extends StatelessWidget {
  const _SocialTile({required this.social});

  final AboutSocial social;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color gold = RoyalPalette.goldFor(context);
    return Tooltip(
      message: social.label,
      child: Material(
        color: theme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: gold.withValues(alpha: 0.34), width: 0.9),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () async {
            await launchUrl(
              Uri.parse(social.url),
              mode: LaunchMode.externalApplication,
            );
          },
          child: SizedBox(
            width: 46,
            height: 46,
            child: Icon(social.icon, size: 22, color: gold),
          ),
        ),
      ),
    );
  }
}

/// عنوان فرعي جوّه الكارت: أخضر الخرطوشة في النهاري، وورق في الليلي.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool dark = RoyalPalette.isDark(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: dark ? RoyalPalette.paper : RoyalPalette.teal,
        ),
      ),
    );
  }
}

/// رقم الإصدار من الحزمة نفسها، مش مكتوب في الشاشة — فمش بيتقادم.
class _AboutVersion extends StatefulWidget {
  const _AboutVersion();

  @override
  State<_AboutVersion> createState() => _AboutVersionState();
}

class _AboutVersionState extends State<_AboutVersion> {
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return FutureBuilder<PackageInfo>(
      future: _info,
      builder: (BuildContext context, AsyncSnapshot<PackageInfo> snapshot) {
        // لو الحزمة مش متاحة (اختبار ويدجت أو منصة مش مدعومة) بنرجع للرقم
        // المكتوب في [Brand.version]، وفي التطبيق نفسه الرقم من الحزمة.
        final String version = snapshot.data?.version ?? Brand.version;
        return Text(
          '${S.version} ${arabicDigits(version)}',
          textAlign: TextAlign.center,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        );
      },
    );
  }
}

/// معيّن ذهبي صغير قبل اسم المصدر.
class _GoldDiamond extends StatelessWidget {
  const _GoldDiamond();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 6,
      height: 6,
      child: CustomPaint(
        painter: _DiamondPainter(RoyalPalette.goldFor(context)),
      ),
    );
  }
}

class _DiamondPainter extends CustomPainter {
  const _DiamondPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      royalDiamondPath(
        Offset(size.width / 2, size.height / 2),
        size.width / 2,
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_DiamondPainter old) => old.color != color;
}

/// «عن التطبيق» كصفحة كاملة، للوصول المباشر من الإعدادات. النافذة
/// ([showAboutSheet]) هي اللي المستخدم بيشوفها عادةً، والصفحة دي بتستخدم
/// نفس المحتوى بالحرف.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: royalAppBar(context, title: S.about),
      body: const RoyalPaper(child: _AboutBody()),
    );
  }
}
