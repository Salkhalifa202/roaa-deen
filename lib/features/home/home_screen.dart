import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/brand.dart';
import '../../core/settings_controller.dart';
import '../../core/strings.dart';
import '../../core/tasbih_state.dart';
import '../../data/adhkar_repository.dart';
import '../../widgets/brand_mark.dart';
import '../adhkar/adhkar_screen.dart';
import '../prayer/next_prayer_card.dart';
import '../prayer/prayer_service.dart';
import '../prayer/prayer_times_screen.dart';
import '../tasbih/tasbih_screen.dart';
import 'home_shell.dart';
import '../../widgets/row_chevron.dart';
import '../asma/asma_screen.dart';
import '../daily/daily_card.dart';
import '../duas/duas_screen.dart';
import '../occasions/occasions_screen.dart';
import '../nawawi/nawawi_screen.dart';
import '../badges/badges_screen.dart';
import '../khatma/khatma_screen.dart';
import '../worship/worship_card.dart';
import '../tools/calendar_screen.dart';
import '../tools/sujud_sahw_screen.dart';
import '../tools/sunan_screen.dart';
import '../tools/zakat_screen.dart';
import '../ruqya/ruqya_screen.dart';
import '../../core/arabic_digits.dart';

/// الشاشة الرئيسية بأقسامها الأربعة:
/// 1) الصلاة القادمة والعد التنازلي + مواقيت اليوم
/// 2) المسبحة الإلكترونية
/// 3) الأذكار اليومية (صباح / مساء / نوم)
/// 4) قصص رُؤى الدينية على يوتيوب
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.repository, this.now});

  /// وقت ثابت يُمرَّر في الاختبارات عشان الصور ما تتغيّرش مع الساعة.
  final DateTime? now;

  /// يُمرَّر في الاختبارات فقط؛ التطبيق بيستخدم المستودع الافتراضي.
  final AdhkarRepository? repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final AdhkarRepository _repository =
      widget.repository ?? AdhkarRepository();
  late final DateTime _now = widget.now ?? DateTime.now();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final hour = _now.hour;
    final greeting = hour >= 5 && hour < 18 ? S.greetingMorning : S.greetingEvening;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: <Widget>[
          Row(
            children: <Widget>[
              const BrandMark(size: 44),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    Brand.appNameAr,
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    Brand.tagline,
                    style: textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              IconButton(
                tooltip: S.settingsTitle,
                onPressed: () => HomeShell.of(context)?.openTab(3),
                icon: const Icon(Icons.settings_outlined),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                greeting,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  formatDateArabic(_now),
                  style: textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 1) الصلاة القادمة
          NextPrayerCard(
            now: _now,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const PrayerTimesScreen(),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _TodayTimesRow(now: _now),

          const SizedBox(height: 12),
          // سجل العبادات اليومي
          WorshipCard(now: _now),

          const SizedBox(height: 12),
          // آية وحديث اليوم
          DailyCard(now: _now),

          const SizedBox(height: 22),
          // 2) المسبحة
          _SectionHeader(
            title: S.sectionTasbih,
            action: S.openFull,
            onAction: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const TasbihScreen()),
            ),
          ),
          const SizedBox(height: 10),
          const _TasbihQuickCard(),

          const SizedBox(height: 22),
          // 3) الأذكار اليومية
          _SectionHeader(
            title: S.sectionAdhkar,
            action: 'الكل',
            onAction: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AdhkarScreen()),
            ),
          ),
          const SizedBox(height: 10),
          _AdhkarCard(
            repository: _repository,
            now: _now,
            onOpen: (period) => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AdhkarScreen(initialCategoryId: period),
              ),
            ),
          ),

          const SizedBox(height: 22),
          // 4) قصص رُؤى
          const _AsmaCard(),
          const _RuqyaCard(),
          const _OccasionsCard(),
          const _DuasCard(),
          const _NawawiCard(),
          const _KhatmaCard(),
          const _BadgesCard(),
          const _CalendarCard(),
          const _ZakatCard(),
          const _SujudCard(),
          const _SunanCard(),
          const _MosqueCard(),
          const _StoriesCard(),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.action,
    this.onAction,
  });

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: <Widget>[
        Text(
          title,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const Spacer(),
        if (action != null)
          TextButton(
            onPressed: onAction,
            child: Text(action!),
          ),
      ],
    );
  }
}

/// شريط مواقيت اليوم الخمسة داخل قسم الصلاة.
class _TodayTimesRow extends StatelessWidget {
  const _TodayTimesRow({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = SettingsController.instance;
    final day = PrayerService.dayFor(
      location: PrayerService.savedOrDefault(),
      methodKey: settings.methodKey,
      hanafi: settings.hanafi,
      // نفس يوم `now` بتاع الشاشة، وإلا المواقيت بتتحسب لليوم الحقيقي
      // والصورة الثابتة في الاختبار بتتغيّر كل يوم بدقيقة.
      date: now,
    );
    final next = PrayerService.next(
      location: PrayerService.savedOrDefault(),
      methodKey: settings.methodKey,
      hanafi: settings.hanafi,
      now: now,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        child: Row(
          children: <Widget>[
            for (final slot in day.slots)
              Expanded(
                child: Column(
                  children: <Widget>[
                    Text(
                      slot.name,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: next.slot.time == slot.time
                            ? theme.colorScheme.secondary
                            : theme.colorScheme.onSurfaceVariant,
                        fontWeight: next.slot.time == slot.time
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatClock(slot.time),
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: next.slot.time == slot.time
                            ? theme.colorScheme.secondary
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// مسبحة سريعة على الشاشة الرئيسية: اضغط الكارت نفسه للعد.
class _TasbihQuickCard extends StatelessWidget {
  const _TasbihQuickCard();

  Future<void> _tap() async {
    await HapticFeedback.lightImpact();
    await TasbihState.increment();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: _tap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.secondary.withValues(alpha: 0.10),
                  border: Border.all(
                    color: theme.colorScheme.secondary.withValues(alpha: 0.35),
                  ),
                ),
                alignment: Alignment.center,
                child: ValueListenableBuilder<int>(
                  valueListenable: TasbihState.count,
                  builder: (context, value, _) => Text(
                    arabicNumber(value),
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    ValueListenableBuilder<int>(
                      valueListenable: TasbihState.phraseIndex,
                      builder: (context, index, _) => Text(
                        S.tasbihPhrases[
                            index.clamp(0, S.tasbihPhrases.length - 1)],
                        style: textTheme.bodyLarge?.copyWith(
                          fontFamily: 'Amiri',
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      S.tasbihHint,
                      style: textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.touch_app_rounded,
                color: theme.colorScheme.secondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// الأذكار اليومية: صباح / مساء / نوم مع نسبة الإنجاز.
class _AdhkarCard extends StatelessWidget {
  const _AdhkarCard({
    required this.repository,
    required this.now,
    required this.onOpen,
  });

  final AdhkarRepository repository;
  final DateTime now;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: repository.load(),
      builder: (context, snapshot) {
        final book = snapshot.data;
        if (book == null) {
          return const Card(
            child: SizedBox(
              height: 96,
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }
        return Card(
          child: Column(
            children: <Widget>[
              for (var i = 0; i < book.categories.length; i++)
                _AdhkarRow(
                  title: book.categories[i].title,
                  done: repository.doneCount(
                    book.categories[i],
                    book.categories[i].id,
                    now,
                  ),
                  total: book.categories[i].items.length,
                  showDivider: i < book.categories.length - 1,
                  onTap: () => onOpen(book.categories[i].id),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _AdhkarRow extends StatelessWidget {
  const _AdhkarRow({
    required this.title,
    required this.done,
    required this.total,
    required this.showDivider,
    required this.onTap,
  });

  final String title;
  final int done;
  final int total;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: showDivider
              ? Border(
                  bottom: BorderSide(color: theme.dividerColor, width: 0.6),
                )
              : null,
        ),
        child: Row(
          children: <Widget>[
            Icon(
              done >= total
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 18,
              color: done >= total
                  ? theme.colorScheme.secondary
                  : theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '${arabicNumber(done)} من ${arabicNumber(total)}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 6),
            RowChevron(
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

/// كارت أسماء الله الحسنى — بيفتح القسم المستقل.
/// كارت الرقية الشرعية — بيفتح القسم.
class _RuqyaCard extends StatelessWidget {
  const _RuqyaCard();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: ListTile(
        title: const Text(S.ruqyaOpen),
        subtitle: Text(
          S.ruqyaSubtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        leading: Icon(
          Icons.shield_moon_rounded,
          color: theme.colorScheme.secondary,
        ),
        trailing: RowChevron(size: 18, color: theme.colorScheme.secondary),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (BuildContext context) => Scaffold(
              appBar: AppBar(title: const Text(S.ruqyaTitle)),
              body: const RuqyaScreen(),
            ),
          ),
        ),
      ),
    );
  }
}

class _AsmaCard extends StatelessWidget {
  const _AsmaCard();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: ListTile(
        title: const Text(S.asmaOpen),
        subtitle: Text(
          S.asmaSubtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        leading: Icon(
          Icons.auto_awesome_rounded,
          color: theme.colorScheme.secondary,
        ),
        trailing: RowChevron(size: 18, color: theme.colorScheme.secondary),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (BuildContext context) => Scaffold(
              appBar: AppBar(title: const Text(S.asmaTitle)),
              body: const AsmaScreen(),
            ),
          ),
        ),
      ),
    );
  }
}

/// بطاقة «قصص رُؤى الدينية» — تفتح قناة يوتيوب.
class _StoriesCard extends StatelessWidget {
  const _StoriesCard();

  Future<void> _open() async {
    final uri = Uri.parse(Brand.youtubeUrl);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: _open,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: theme.colorScheme.secondary.withValues(alpha: 0.45),
            ),
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: <Color>[
                theme.colorScheme.secondary.withValues(alpha: 0.16),
                theme.colorScheme.surface,
              ],
            ),
          ),
          padding: const EdgeInsets.all(18),
          child: Row(
            children: <Widget>[
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.secondary,
                ),
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: theme.colorScheme.onSecondary,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      Brand.storiesTitle,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      Brand.storiesSubtitle,
                      style: textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.open_in_new_rounded,
                size: 18,
                color: theme.colorScheme.secondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// كارت بطاقات المناسبات — بيفتح القسم.
class _OccasionsCard extends StatelessWidget {
  const _OccasionsCard();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: ListTile(
        title: const Text(S.occasionsOpen),
        subtitle: Text(
          S.occasionsSubtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        leading: Icon(
          Icons.celebration_rounded,
          color: theme.colorScheme.secondary,
        ),
        trailing: RowChevron(size: 18, color: theme.colorScheme.secondary),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (BuildContext context) => Scaffold(
              appBar: AppBar(title: const Text(S.occasionsTitle)),
              body: const OccasionsScreen(),
            ),
          ),
        ),
      ),
    );
  }
}

/// كارت جوامع الدعاء — بيفتح القسم بتبويبيه.
class _DuasCard extends StatelessWidget {
  const _DuasCard();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: ListTile(
        title: const Text(S.duasOpen),
        subtitle: Text(
          S.duasSubtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        leading: Icon(
          Icons.volunteer_activism_rounded,
          color: theme.colorScheme.secondary,
        ),
        trailing: RowChevron(size: 18, color: theme.colorScheme.secondary),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (BuildContext context) => Scaffold(
              appBar: AppBar(title: const Text(S.duasTitle)),
              body: const DuasScreen(),
            ),
          ),
        ),
      ),
    );
  }
}

/// كارت الأربعين النووية — بيفتح القسم.
class _NawawiCard extends StatelessWidget {
  const _NawawiCard();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: ListTile(
        title: const Text(S.nawawiOpen),
        subtitle: Text(
          S.nawawiSubtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        leading: Icon(
          Icons.menu_book_rounded,
          color: theme.colorScheme.secondary,
        ),
        trailing: RowChevron(size: 18, color: theme.colorScheme.secondary),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (BuildContext context) => Scaffold(
              appBar: AppBar(title: const Text(S.nawawiTitle)),
              body: const NawawiScreen(),
            ),
          ),
        ),
      ),
    );
  }
}

/// كارت ختمة القرآن — بيفتح شاشة الخطة.
class _KhatmaCard extends StatelessWidget {
  const _KhatmaCard();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: ListTile(
        title: const Text(S.khatmaOpen),
        subtitle: Text(
          S.khatmaSubtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        leading: Icon(
          Icons.auto_stories_rounded,
          color: theme.colorScheme.secondary,
        ),
        trailing: RowChevron(size: 18, color: theme.colorScheme.secondary),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (BuildContext context) => Scaffold(
              appBar: AppBar(title: const Text(S.khatmaTitle)),
              body: const KhatmaScreen(),
            ),
          ),
        ),
      ),
    );
  }
}

/// كارت التقويم والصيام.
class _CalendarCard extends StatelessWidget {
  const _CalendarCard();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: ListTile(
        title: const Text(S.calendarOpen),
        subtitle: Text(
          S.calendarSubtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        leading: Icon(
          Icons.calendar_month_rounded,
          color: theme.colorScheme.secondary,
        ),
        trailing: RowChevron(size: 18, color: theme.colorScheme.secondary),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (BuildContext context) => Scaffold(
              appBar: AppBar(title: const Text(S.calendarTitle)),
              body: const CalendarScreen(),
            ),
          ),
        ),
      ),
    );
  }
}

/// كارت السنن المهجورة.
class _SunanCard extends StatelessWidget {
  const _SunanCard();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: ListTile(
        title: const Text(S.sunanOpen),
        subtitle: Text(
          S.sunanSubtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        leading: Icon(
          Icons.auto_awesome_rounded,
          color: theme.colorScheme.secondary,
        ),
        trailing: RowChevron(size: 18, color: theme.colorScheme.secondary),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (BuildContext context) => Scaffold(
              appBar: AppBar(title: const Text(S.sunanTitle)),
              body: const SunanScreen(),
            ),
          ),
        ),
      ),
    );
  }
}


/// كارت الأوسمة: مدخل هادي، ما بيعرضش عدّاد ولا إشعار.
class _BadgesCard extends StatelessWidget {
  const _BadgesCard();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: ListTile(
        title: const Text(S.badgesTitle),
        subtitle: Text(
          S.badgesSubtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        leading: Icon(
          Icons.workspace_premium_rounded,
          color: theme.colorScheme.secondary,
        ),
        trailing: RowChevron(size: 18, color: theme.colorScheme.secondary),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (BuildContext context) => Scaffold(
              appBar: AppBar(title: const Text(S.badgesTitle)),
              body: const BadgesScreen(),
            ),
          ),
        ),
      ),
    );
  }
}

/// كارت سجود السهو.
class _SujudCard extends StatelessWidget {
  const _SujudCard();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: ListTile(
        title: const Text(S.sujudOpen),
        subtitle: Text(
          S.sujudSubtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        leading: Icon(
          Icons.self_improvement_rounded,
          color: theme.colorScheme.secondary,
        ),
        trailing: RowChevron(size: 18, color: theme.colorScheme.secondary),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (BuildContext context) => Scaffold(
              appBar: AppBar(title: const Text(S.sujudTitle)),
              body: const SujudSahwScreen(),
            ),
          ),
        ),
      ),
    );
  }
}

/// كارت حاسبة الزكاة.
class _ZakatCard extends StatelessWidget {
  const _ZakatCard();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: ListTile(
        title: const Text(S.zakatOpen),
        subtitle: Text(
          S.zakatSubtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        leading: Icon(
          Icons.calculate_rounded,
          color: theme.colorScheme.secondary,
        ),
        trailing: RowChevron(size: 18, color: theme.colorScheme.secondary),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (BuildContext context) => Scaffold(
              appBar: AppBar(title: const Text(S.zakatTitle)),
              body: const ZakatScreen(),
            ),
          ),
        ),
      ),
    );
  }
}

/// زر أقرب مسجد — بيفتح خرائط جوجل على المساجد حوالين الموقع الحالي.
class _MosqueCard extends StatelessWidget {
  const _MosqueCard();

  Future<void> _openMaps() async {
    final PrayerLocation location = PrayerService.savedOrDefault();
    final String query =
        'https://www.google.com/maps/search/mosque/@'
        '${location.latitude},${location.longitude},15z';
    await launchUrl(Uri.parse(query), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: ListTile(
        title: const Text(S.mosqueOpen),
        subtitle: Text(
          S.mosqueSubtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        leading: Icon(
          Icons.mosque_rounded,
          color: theme.colorScheme.secondary,
        ),
        trailing: RowChevron(size: 18, color: theme.colorScheme.secondary),
        onTap: _openMaps,
      ),
    );
  }
}
