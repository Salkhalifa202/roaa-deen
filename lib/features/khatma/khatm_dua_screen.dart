import 'package:material_ui/material_ui.dart';

import '../../core/marked_text.dart';
import '../../core/strings.dart';
import '../../theme/app_theme.dart';
import '../../theme/royal_ornament.dart';
import 'khatm_dua.dart';

/// صفحة «دعاء ختم القرآن»: الدعاء نفسه، بخط كبير وتنسيق فخم.
///
/// القرار (٢ يناير ٢٠٢٧، صاحب التطبيق): الصفحة الأساسية فيها الدعاء بس —
/// بلا مصدر، بلا راوٍ، بلا نسبة، وبلا أي بلوك علمي ظاهر. كل الكلام العلمي
/// اللي كان هنا انتقل لصفحة «عن الدعاء»، ورا لينك هادي في آخر الصفحة.
class KhatmDuaScreen extends StatelessWidget {
  const KhatmDuaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color gold = RoyalPalette.goldFor(context);
    return RoyalSectionScaffold(
      title: S.khatmDuaTitle,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
        children: <Widget>[
          const SizedBox(height: 4),
          RoyalCard(
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 26),
            child: SelectableText(
              KhatmDua.suggestedText,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: AppTheme.longTextFont,
                // الحركات والرموز (ﷺ و۝) مش كلها في Scheherazade، فـAmiri
                // احتياطي بيمنع المربع الأسود.
                fontFamilyFallback: const <String>[AppTheme.textFont],
                fontSize: 23,
                height: 2.2,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Center(
            child: SizedBox(
              width: 120,
              child: RoyalRule(height: 10, color: gold.withValues(alpha: 0.7)),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) => const KhatmDuaAboutScreen(),
                ),
              ),
              child: Text(
                S.khatmDuaAbout,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// «عن الدعاء»: كل الكلام العلمي — النسبة، والفعل الثابت بسنده، وقول مجاهد،
/// ومواقف الأئمة، ودرجة الصيغة، وما تم استبعاده. صفحة فرعية مقصودة، مش
/// بلوك في وش المستخدم.
class KhatmDuaAboutScreen extends StatelessWidget {
  const KhatmDuaAboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    // خط Cairo مفيهوش رسم «ﷺ»، فكان بيطلع مربع فاضي. Amiri كخط احتياطي
    // بيرسمه، والنص العادي بيفضل Cairo.
    final TextTheme t = theme.textTheme;
    final Color gold = RoyalPalette.goldFor(context);
    final Color muted = theme.colorScheme.onSurfaceVariant;
    return RoyalSectionScaffold(
      title: S.khatmDuaAbout,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        children: <Widget>[
          _Note(t: t, text: KhatmDua.headline, tone: gold),
          const SizedBox(height: 8),
          Text(
            KhatmDua.headlineNote,
            style: t.bodySmall?.copyWith(color: muted, height: 1.9),
          ),
          const SizedBox(height: 22),
          _SectionTitle('الفعل الثابت', gold: gold, t: t),
          const SizedBox(height: 8),
          SelectableText(
            KhatmDua.anasText,
            textDirection: TextDirection.rtl,
            style: t.titleMedium?.copyWith(
              fontFamily: AppTheme.longTextFont,
              // الحركات والرموز (ﷺ و۝) مش كلها في Scheherazade، فـAmiri
              // احتياطي بيمنع المربع الأسود.
              fontFamilyFallback: const <String>[AppTheme.textFont],
              height: 2.0,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            KhatmDua.anasSource,
            style: t.labelSmall?.copyWith(color: muted, height: 1.8),
          ),
          const SizedBox(height: 6),
          MarkedText(
            KhatmDua.anasNote,
            style: t.labelSmall?.copyWith(color: muted, height: 1.8),
          ),
          const SizedBox(height: 22),
          _SectionTitle('قول مجاهد', gold: gold, t: t),
          const SizedBox(height: 8),
          SelectableText(
            KhatmDua.mujahidText,
            textDirection: TextDirection.rtl,
            style: t.titleMedium?.copyWith(
              fontFamily: AppTheme.longTextFont,
              // الحركات والرموز (ﷺ و۝) مش كلها في Scheherazade، فـAmiri
              // احتياطي بيمنع المربع الأسود.
              fontFamilyFallback: const <String>[AppTheme.textFont],
              height: 2.0,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            KhatmDua.mujahidSource,
            style: t.labelSmall?.copyWith(color: muted, height: 1.8),
          ),
          const SizedBox(height: 22),
          _SectionTitle('مواقف الأئمة', gold: gold, t: t),
          const SizedBox(height: 8),
          Text(
            KhatmDua.imamsNote,
            style: t.bodySmall?.copyWith(color: muted, height: 1.9),
          ),
          const SizedBox(height: 22),
          _SectionTitle(KhatmDua.suggestedTitle, gold: gold, t: t),
          const SizedBox(height: 8),
          Text(
            KhatmDua.suggestedSource,
            style: t.labelSmall?.copyWith(color: muted, height: 1.8),
          ),
          const SizedBox(height: 6),
          Text(
            KhatmDua.suggestedGrading,
            style: t.labelSmall?.copyWith(color: muted, height: 1.8),
          ),
          const SizedBox(height: 22),
          _SectionTitle('ما تم استبعاده', gold: gold, t: t),
          const SizedBox(height: 8),
          Text(
            KhatmDua.excludedNote,
            style: t.labelSmall?.copyWith(color: muted, height: 1.8),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {required this.gold, required this.t});

  final String text;
  final Color gold;
  final TextTheme t;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(width: 4, height: 16, color: gold),
        const SizedBox(width: 8),
        Expanded(
          child: MarkedText(
            text,
            style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.t, required this.text, required this.tone});

  final TextTheme t;
  final String text;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tone.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: MarkedText(
          text,
          style: t.bodySmall?.copyWith(
            height: 1.9,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
