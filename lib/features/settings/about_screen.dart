// شاشة «عن التطبيق»: الهوية، وصف قصير، الشكر والتقدير بمصادر كل شيء
// جوه التطبيق، ومدخل لشاشة التراخيص الكاملة.
//
// قائمة المصادر هنا هي اللي المستخدم بيقراها، ونص التراخيص الحرفي (MIT
// وغيره) في [LegalNoticesScreen] — الاتنين مش بديل عن بعض.
//
// التواصل وحسابات السوشيال مش في الشاشة لحد ما صاحب التطبيق يحدد وسيلة
// رسمية؛ مفيش إيميل ولا رقم مخترع.
import 'package:material_ui/material_ui.dart';

import '../../core/brand.dart';
import '../../core/strings.dart';
import '../../widgets/brand_mark.dart';
import 'legal_notices_screen.dart';

/// مصدر واحد في قائمة الشكر: الاسم، اللي بيقدّمه، والرابط.
class AboutCredit {
  const AboutCredit(this.name, this.role, {this.url, this.english});

  final String name;
  final String role;
  final String? url;

  /// النص الإنجليزي لما المصدر بيطلب صيغة إنجليزية معتمدة.
  final String? english;
}

/// المصادر اللي التطبيق مبني عليها.
const List<AboutCredit> kAboutCredits = <AboutCredit>[
  // النص ده معتمد من مجمع الملك فهد بالنص، ومينفعش يتغيّر أو يتقصّر.
  AboutCredit(
    'صفحات المصحف الشريف',
    'مصحف المدينة النبوية، من إنتاج مجمع الملك فهد لطباعة المصحف الشريف '
        'بالمدينة المنورة (qurancomplex.gov.sa)، وقد اعتمد المجمع نشر نسخته '
        'الرقمية لجميع المسلمين ليُستفاد منها في التطبيقات الحاسوبية.',
    url: 'qurancomplex.gov.sa',
    english: "Qur'an pages: the Madinah Mushaf, produced by the King Fahd "
        "Glorious Qur'an Printing Complex, Madinah (qurancomplex.gov.sa). "
        'The Complex has approved publication of its digital edition for all '
        'Muslims, to be used in computer applications.',
  ),
  AboutCredit(
    'مشروع تنزيل',
    'نص القرآن الكريم العثماني',
    url: 'tanzil.net',
  ),
  AboutCredit(
    'Quran.com',
    'نص التجويد (uthmani_tajweed)',
    url: 'quran.com',
  ),
  AboutCredit(
    'MP3Quran',
    'التلاوات الصوتية (بثّ، مش مضمّنة)',
    url: 'mp3quran.net',
  ),
  AboutCredit(
    'أسماء السور',
    'Naveed Ahmad وMuath Ahmed Ibn-Hassan، من مكتبة القرآن الشاملة Quranic '
        'Universal Library (qul.tarteel.ai)، رخصة CC BY 4.0.',
    url: 'qul.tarteel.ai',
    english: 'Surah name artwork: Naveed Ahmad and Muath Ahmed Ibn-Hassan for '
        'the Quranic Universal Library (qul.tarteel.ai), CC BY 4.0.',
  ),
  AboutCredit(
    'حصن المسلم',
    'أذكار الكتاب — مستودع asellam/HisnElMuslim، رخصة MIT',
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
      appBar: AppBar(title: const Text(S.about)),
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
          _Section(title: S.aboutThanks),
          Card(
            child: Column(
              children: <Widget>[
                for (int i = 0; i < kAboutCredits.length; i++)
                  _CreditRow(
                    credit: kAboutCredits[i],
                    last: i == kAboutCredits.length - 1,
                  ),
              ],
            ),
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
                    appBar: AppBar(title: const Text(S.legalTitle)),
                    body: const LegalNoticesScreen(),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            '${S.version} 1.0.0 · ${Brand.packageId}',
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(color: muted),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _CreditRow extends StatelessWidget {
  const _CreditRow({required this.credit, required this.last});

  final AboutCredit credit;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color muted = theme.colorScheme.onSurfaceVariant;
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      credit.name,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      credit.role,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: muted,
                        height: 1.6,
                      ),
                    ),
                    if (credit.english != null) ...<Widget>[
                      const SizedBox(height: 6),
                      Text(
                        credit.english!,
                        textDirection: TextDirection.ltr,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: muted.withValues(alpha: 0.8),
                          height: 1.5,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (credit.url != null) ...<Widget>[
                const SizedBox(width: 10),
                Text(
                  credit.url!,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.secondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (!last) const Divider(height: 1, indent: 16, endIndent: 16),
      ],
    );
  }
}
