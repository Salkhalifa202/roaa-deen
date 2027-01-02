// شاشة «عن التطبيق»: الهوية، وصف قصير، الشكر والتقدير بمصادر كل شيء
// جوه التطبيق، ومدخل لشاشة التراخيص الكاملة.
//
// قائمة المصادر هنا هي اللي المستخدم بيقراها، ونص التراخيص الحرفي (MIT
// وغيره) في [LegalNoticesScreen] — الاتنين مش بديل عن بعض.
//
// التواصل وحسابات السوشيال مش في الشاشة لحد ما صاحب التطبيق يحدد وسيلة
// رسمية؛ مفيش إيميل ولا رقم مخترع.
import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import '../../core/brand.dart';
import '../../core/strings.dart';
import '../../widgets/brand_mark.dart';
import 'legal_notices_screen.dart';
import '../../theme/royal_ornament.dart';

/// مصدر واحد في قائمة الشكر: الاسم، اللي بيقدّمه، والرابط.
class AboutCredit {
  const AboutCredit(this.name, this.role, {this.url, this.note, this.english});

  final String name;
  final String role;
  final String? url;

  /// نص الاعتماد الكامل لما المصدر بيطلب صيغة معتمدة بالنص.
  final String? note;

  /// النص الإنجليزي لما المصدر بيطلب صيغة إنجليزية معتمدة.
  final String? english;
}

/// المصادر اللي التطبيق بيستخدمها فعلاً، وكل واحد بنسبته وترخيصه.
///
/// القاعدة: مفيش سطر هنا لمصدر مش مستخدم في التطبيق، ومفيش مصدر مستخدم
/// من غير سطر. التفاصيل الكاملة ونص التراخيص في شاشة «التراخيص والمصادر».
const List<AboutCredit> kAboutCredits = <AboutCredit>[
  // التفسير المضمّن بقرار صاحب التطبيق؛ الشرط مسجَّل في docs/release.md.
  AboutCredit(
    'مركز تفسير للدراسات القرآنية',
    'المختصر في التفسير',
    url: 'https://tafsir.net',
  ),
  // النص ده معتمد من مجمع الملك فهد بالنص، ومينفعش يتغيّر أو يتقصّر.
  AboutCredit(
    'مجمع الملك فهد لطباعة المصحف الشريف',
    'qurancomplex.gov.sa — صفحات المصحف',
    url: 'qurancomplex.gov.sa',
    note: 'مصحف المدينة النبوية، من إنتاج مجمع الملك فهد لطباعة المصحف الشريف '
        'بالمدينة المنورة (qurancomplex.gov.sa)، وقد اعتمد المجمع نشر نسخته '
        'الرقمية لجميع المسلمين ليُستفاد منها في التطبيقات الحاسوبية.',
    english: "Qur'an pages: the Madinah Mushaf, produced by the King Fahd "
        "Glorious Qur'an Printing Complex, Madinah (qurancomplex.gov.sa). "
        'The Complex has approved publication of its digital edition for all '
        'Muslims, to be used in computer applications.',
  ),
  AboutCredit(
    'Ayman Siddiqui',
    'نسخة التجويد الملوّنة من خطوط V4، على رسم مجمع الملك فهد ومخطط ألوان '
        'دار المعرفة',
  ),
  AboutCredit(
    'مكتبة القرآن الشاملة (QUL)',
    'qul.tarteel.ai — رسوم أسماء السور — رخصة CC BY 4.0',
    url: 'qul.tarteel.ai',
    note: 'Naveed Ahmad وMuath Ahmed Ibn-Hassan، من مكتبة القرآن الشاملة '
        'Quranic Universal Library (qul.tarteel.ai)، رخصة CC BY 4.0. '
        'يُعرض الرسم كما هو دون تعديل.',
    english: 'Surah name artwork: Naveed Ahmad and Muath Ahmed Ibn-Hassan for '
        'the Quranic Universal Library (qul.tarteel.ai), CC BY 4.0.',
  ),
  AboutCredit(
    'مشروع تنزيل',
    'tanzil.net — نص القرآن العثماني — رخصة CC BY 3.0',
    url: 'tanzil.net',
  ),
  AboutCredit(
    'Quran.com',
    'quran.com — نص التجويد وبيانات التنقّل',
    url: 'quran.com',
  ),
  AboutCredit(
    'MP3Quran',
    'mp3quran.net — التلاوات الصوتية (بثّ، غير مضمّنة)',
    url: 'mp3quran.net',
  ),
  AboutCredit(
    'حصن المسلم',
    'asellam/HisnElMuslim — رخصة MIT',
    url: 'github.com/asellam/HisnElMuslim',
  ),
  AboutCredit(
    'كتب الحديث',
    'البخاري (الطبعة السلطانية) ومسلم (ترقيم عبد الباقي) والأربعون النووية '
        'وسنن الدارقطني — المكتبة الشاملة، والطبعات مكتوبة على كل بطاقة',
  ),
];

/// شاشة «عن التطبيق».
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color muted = theme.colorScheme.onSurfaceVariant;
    return Scaffold(
      appBar: royalAppBar(context, title: S.about),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
        children: <Widget>[
          Center(child: BrandMark(size: 88)),
          const SizedBox(height: 14),
          Text(
            Brand.appNameAr,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${Brand.appNameEn} · ${Brand.tagline}',
            textAlign: TextAlign.center,
            style: theme.textTheme.labelMedium?.copyWith(color: muted),
          ),
          const SizedBox(height: 22),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                S.aboutIntro,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.9),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            S.aboutThanksTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          // سطر لكل مصدر، زي صفحة الشكر في المرجع: الاسم، وبعده اللي
          // بيقدّمه وترخيصه.
          for (final AboutCredit credit in kAboutCredits)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _CreditLine(credit: credit),
            ),
          const SizedBox(height: 18),
          Card(
            child: ListTile(
              leading: const Icon(Icons.description_outlined),
              title: const Text(S.legalTitle),
              subtitle: Text(
                S.aboutLegalHint,
                style: theme.textTheme.labelSmall?.copyWith(color: muted),
              ),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) => Scaffold(
                    appBar: royalAppBar(context, title: S.legalTitle),
                    body: const LegalNoticesScreen(),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            '${S.version} ${arabicDigits(Brand.version)} · ${Brand.packageId}',
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(color: muted),
          ),
        ],
      ),
    );
  }
}

class _CreditLine extends StatelessWidget {
  const _CreditLine({required this.credit});

  final AboutCredit credit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color muted = theme.colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          '— ${credit.name}',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            height: 1.6,
          ),
        ),
        Text(
          credit.role,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelMedium?.copyWith(
            color: muted,
            height: 1.7,
          ),
        ),
        if (credit.note != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              credit.note!,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: muted,
                height: 1.7,
              ),
            ),
          ),
        if (credit.english != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              credit.english!,
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              style: theme.textTheme.labelSmall?.copyWith(
                color: muted.withValues(alpha: 0.75),
                height: 1.5,
                fontSize: 10,
              ),
            ),
          ),
      ],
    );
  }
}
