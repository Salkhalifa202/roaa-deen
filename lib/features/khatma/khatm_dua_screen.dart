import 'package:material_ui/material_ui.dart';

import '../../core/strings.dart';
import '../../theme/app_theme.dart';
import 'khatm_dua.dart';

/// صفحة «دعاء ختم القرآن»: الفعل الثابت بسنده، والتنبيه، وصيغة مقترحة
/// بدرجتها. مفيش نص بينسب للنبي ﷺ على إنه دعاء ختم، لأن ما ثبتش.
class KhatmDuaScreen extends StatelessWidget {
  const KhatmDuaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme t = theme.textTheme;
    final Color gold = theme.colorScheme.secondary;
    final Color muted = theme.colorScheme.onSurfaceVariant;
    return Scaffold(
      appBar: AppBar(title: const Text(S.khatmDuaTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        children: <Widget>[
          _Note(theme: theme, text: KhatmDua.headline, tone: gold),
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
              fontFamily: AppTheme.textFont,
              height: 2.0,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            KhatmDua.anasSource,
            style: t.labelSmall?.copyWith(color: muted, height: 1.8),
          ),
          const SizedBox(height: 6),
          Text(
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
              fontFamily: AppTheme.textFont,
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
          SelectableText(
            KhatmDua.suggestedText,
            textDirection: TextDirection.rtl,
            style: t.titleMedium?.copyWith(
              fontFamily: AppTheme.textFont,
              height: 2.0,
            ),
          ),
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
          child: Text(
            text,
            style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.theme, required this.text, required this.tone});

  final ThemeData theme;
  final String text;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: tone.withValues(alpha: 0.35)),
      ),
      child: Text(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w700,
          height: 1.7,
        ),
      ),
    );
  }
}
