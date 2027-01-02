import 'dart:async';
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
import '../daily/daily_content.dart';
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
import '../../theme/royal_ornament.dart';
import '../../theme/app_theme.dart';

/// الشاشة الرئيسية بأقسامها الأربعة:
/// 1) الصلاة القادمة والعد التنازلي + مواقيت اليوم
/// 2) المسبحة الإلكترونية
/// 3) الأذكار اليومية (صباح / مساء / نوم)
/// 4) قصص رُؤى الدينية على يوتيوب
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.repository, this.now, this.daily, this.clock});

  /// وقت ثابت يُمرَّر في الاختبارات عشان الصور ما تتغيّرش مع الساعة.
  final DateTime? now;

  /// ساعة قابلة للحقن: الاختبار بيزوّد الوقت وبيتأكد إن الشاشة بتمشي معاه.
  final DateTime Function()? clock;

  /// يُمرَّر في الاختبارات فقط؛ التطبيق بيستخدم المستودع الافتراضي.
  final AdhkarRepository? repository;

  /// محتوى «آية وحديث اليوم» يُمرَّر في الاختبارات عشان الصورة تبقى ثابتة:
  /// الكارت بيقرا الملف بنفسه، ولو القراءة اتأخرت الصورة بتطلع على اللودر
  /// (حصل فعلًا على CI: home dark طلعت بلودر والاختبار سقط).
  final DailyContent? daily;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  late final AdhkarRepository _repository =
      widget.repository ?? AdhkarRepository();
  late DateTime _now = _readNow();
  Timer? _ticker;

  /// الساعة بتتقري من جديد كل دقيقة. `late final` كانت بتخلي الشاشة تعرض
  /// وقت فتح التطبيق للأبد: IndexedStack بتبني الصفحة مرة واحدة، فالكارت
  /// والعداد والتواريخ كلهم بيفضلوا مجمّدين — وبعد نص الليل الشاشة بتفضل
  /// بتاريخ امبارح.
  ///
  /// الدقيقة كفاية: العدّاد بالدقايق، والتحية بتتغيّر كل ساعة، والتاريخ كل
  /// يوم. إعادة بناء الشاشة كل ثانية من غير ما يتغيّر حاجة بتاكل بطارية
  /// من غير فايدة.
  DateTime _readNow() => widget.now ?? widget.clock?.call() ?? DateTime.now();

  /// مفتاح الدقيقة المعروضة: بنقارن القيمة اللي هتتعرض مش الـDateTime نفسه،
  /// فنبضة ما غيّرتش حاجة ما بتبنيش الشاشة من جديد.
  static String _minuteKey(DateTime t) =>
      '${t.year}-${t.month}-${t.day}-${t.hour}-${t.minute}';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startTicker();
  }

  /// لو الاختبار مرّر وقتًا ثابتًا مفيش مؤقّت: الصورة لازم تفضل ثابتة.
  void _startTicker() {
    if (widget.now != null) return;
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!mounted) return;
      final DateTime next = _readNow();
      if (_minuteKey(next) == _minuteKey(_now)) return;
      setState(() => _now = next);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // رجوع من الخلفية: اقرا الساعة فورًا وبعدين ارجع للنّبض.
      final DateTime next = _readNow();
      if (_minuteKey(next) != _minuteKey(_now) && mounted) {
        setState(() => _now = next);
      }
      _startTicker();
    } else {
      // في الخلفية: مفيش إعادة بناء لشاشة محدش شايفها.
      _ticker?.cancel();
      _ticker = null;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final hour = _now.hour;
    final greeting = hour >= 5 && hour < 18 ? S.greetingMorning : S.greetingEvening;

    return RoyalPaper(
      child: SafeArea(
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
          const SizedBox(height: 8),
          const RoyalRule(height: 10),
          const SizedBox(height: 6),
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
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        formatDateArabic(_now),
                        style: textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      // التاريخ الهجري جنب الميلادي: التقويم حساب أم القرى،
                      // والفرق عن الرؤية يوم ممكن.
                      Text(
                        hijriLabel(_now),
                        style: textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 1) الصلاة القادمة
          NextPrayerCard(
            now: _now,
            onTap: () => openSection(
              context,
              S.navPrayer,
              const PrayerTimesScreen(),
            ),
          ),
          const SizedBox(height: 10),
          _TodayTimesRow(now: _now),

          const SizedBox(height: 12),
          // سجل العبادات اليومي
          WorshipCard(now: _now),

          const SizedBox(height: 12),
          // آية وحديث اليوم
          DailyCard(now: _now, content: widget.daily),

          const SizedBox(height: 22),
          // 2) المسبحة
          RoyalSectionHeader(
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
          RoyalSectionHeader(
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
      ),
    );
  }
}

/// شريط مواقيت اليوم الخمسة داخل قسم الصلاة.
/// مفتاح صوت الأذان لصلاة واحدة: بيبان مفتوح (ذهبي) أو مقفول (باهت).
class _AdhanSpeakerToggle extends StatelessWidget {
  const _AdhanSpeakerToggle({required this.prayerKey});

  final String prayerKey;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final SettingsController settings = SettingsController.instance;
    final bool on = settings.adhanPrayers.contains(prayerKey);
    return InkResponse(
      radius: 16,
      onTap: () async {
        final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
        await settings.setAdhanPrayer(prayerKey, !on);
        messenger.showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 2),
            content: Text(on ? S.adhanToggleOff : S.adhanToggleOn),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Icon(
          on ? Icons.volume_up_rounded : Icons.volume_off_rounded,
          size: 15,
          color: on
              ? theme.colorScheme.secondary
              : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}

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

    return AnimatedBuilder(
      animation: settings,
      builder: (BuildContext context, Widget? _) => Card(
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
                      // أسماء الصلوات بأميري (زي الكارت): القاهرة بتقرّي
                      // «الظهر» كأنها «الظهور».
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontFamily: AppTheme.textFont,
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
                    const SizedBox(height: 2),
                    // مفتاح صوت الأذان لكل صلاة على حدة: بيقفل أذان صلاة
                    // واحدة من غير ما يقفل الباقي.
                    _AdhanSpeakerToggle(prayerKey: slot.key),
                  ],
                ),
              ),
          ],
        ),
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
                      // الذكر المختار من مكتبة المسبحة، مش الأربعة الكلاسيك:
                      // لو المستخدم اختار ذكر تاني، الكارت لازم يتبعه.
                      valueListenable: TasbihState.dhikrIndex,
                      builder: (context, index, _) => Text(
                        TasbihState.dhikr.text,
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
    return RoyalLinkCard(
      title: S.ruqyaOpen,
      subtitle: S.ruqyaSubtitle,
      icon: Icons.shield_moon_rounded,
      onTap: () => openSection(context, S.ruqyaTitle, const RuqyaScreen()),
    );
  }
}

class _AsmaCard extends StatelessWidget {
  const _AsmaCard();

  @override
  Widget build(BuildContext context) {
    return RoyalLinkCard(
      title: S.asmaOpen,
      subtitle: S.asmaSubtitle,
      icon: Icons.auto_awesome_rounded,
      onTap: () => openSection(
        context,
        S.asmaTitle,
        const AsmaScreen(),
        // «الحسنى» بخط أميري: خط العناوين بيلزق حاءها في سينها.
        // أميري بوزن ونِسَبِه أصغر بصرياً من خط الأقسام، فبنكبّره وبنثقّله
        // عشان يقعد مع باقي الخراطيش.
      ),
    );
  }
}

/// بطاقة «قصص رُؤى الدينية» — تفتح قناة يوتيوب.
class _StoriesCard extends StatelessWidget {
  const _StoriesCard();

  Future<void> _open() async {
    final Uri uri = Uri.parse(Brand.youtubeUrl);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return RoyalLinkCard(
      title: Brand.storiesTitle,
      subtitle: Brand.storiesSubtitle,
      icon: Icons.play_circle_fill_rounded,
      onTap: _open,
      trailing: Icon(
        Icons.open_in_new_rounded,
        size: 18,
        color: Theme.of(context).colorScheme.secondary,
      ),
    );
  }
}

/// كارت بطاقات المناسبات — بيفتح القسم.
class _OccasionsCard extends StatelessWidget {
  const _OccasionsCard();

  @override
  Widget build(BuildContext context) {
    return RoyalLinkCard(
      title: S.occasionsOpen,
      subtitle: S.occasionsSubtitle,
      icon: Icons.celebration_rounded,
      onTap: () => openSection(context, S.occasionsTitle, const OccasionsScreen()),
    );
  }
}

/// كارت جوامع الدعاء — بيفتح القسم بتبويبيه.
class _DuasCard extends StatelessWidget {
  const _DuasCard();

  @override
  Widget build(BuildContext context) {
    return RoyalLinkCard(
      title: S.duasOpen,
      subtitle: S.duasSubtitle,
      icon: Icons.volunteer_activism_rounded,
      onTap: () => openSection(context, S.duasTitle, const DuasScreen()),
    );
  }
}

/// كارت الأربعين النووية — بيفتح القسم.
class _NawawiCard extends StatelessWidget {
  const _NawawiCard();

  @override
  Widget build(BuildContext context) {
    return RoyalLinkCard(
      title: S.nawawiOpen,
      subtitle: S.nawawiSubtitle,
      icon: Icons.menu_book_rounded,
      onTap: () => openSection(context, S.nawawiTitle, const NawawiScreen()),
    );
  }
}

/// كارت ختمة القرآن — بيفتح شاشة الخطة.
class _KhatmaCard extends StatelessWidget {
  const _KhatmaCard();

  @override
  Widget build(BuildContext context) {
    return RoyalLinkCard(
      title: S.khatmaOpen,
      subtitle: S.khatmaSubtitle,
      icon: Icons.auto_stories_rounded,
      onTap: () => openSection(context, S.khatmaTitle, const KhatmaScreen()),
    );
  }
}

/// كارت التقويم والصيام.
class _CalendarCard extends StatelessWidget {
  const _CalendarCard();

  @override
  Widget build(BuildContext context) {
    return RoyalLinkCard(
      title: S.calendarOpen,
      subtitle: S.calendarSubtitle,
      icon: Icons.calendar_month_rounded,
      onTap: () => openSection(context, S.calendarTitle, const CalendarScreen()),
    );
  }
}

/// كارت السنن المهجورة.
class _SunanCard extends StatelessWidget {
  const _SunanCard();

  @override
  Widget build(BuildContext context) {
    return RoyalLinkCard(
      title: S.sunanOpen,
      subtitle: S.sunanSubtitle,
      icon: Icons.auto_awesome_rounded,
      onTap: () => openSection(context, S.sunanTitle, const SunanScreen()),
    );
  }
}


/// كارت الأوسمة: مدخل هادي، ما بيعرضش عدّاد ولا إشعار.
class _BadgesCard extends StatelessWidget {
  const _BadgesCard();

  @override
  Widget build(BuildContext context) {
    return RoyalLinkCard(
      title: S.badgesTitle,
      subtitle: S.badgesSubtitle,
      icon: Icons.workspace_premium_rounded,
      onTap: () => openSection(context, S.badgesTitle, const BadgesScreen()),
    );
  }
}

/// كارت سجود السهو.
class _SujudCard extends StatelessWidget {
  const _SujudCard();

  @override
  Widget build(BuildContext context) {
    return RoyalLinkCard(
      title: S.sujudOpen,
      subtitle: S.sujudSubtitle,
      icon: Icons.self_improvement_rounded,
      onTap: () => openSection(context, S.sujudTitle, const SujudSahwScreen()),
    );
  }
}

/// كارت حاسبة الزكاة.
class _ZakatCard extends StatelessWidget {
  const _ZakatCard();

  @override
  Widget build(BuildContext context) {
    return RoyalLinkCard(
      title: S.zakatOpen,
      subtitle: S.zakatSubtitle,
      icon: Icons.calculate_rounded,
      onTap: () => openSection(context, S.zakatTitle, const ZakatScreen()),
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
    return RoyalLinkCard(
      title: S.mosqueOpen,
      subtitle: S.mosqueSubtitle,
      icon: Icons.mosque_rounded,
      onTap: _openMaps,
    );
  }
}

/// يفتح قسماً داخل الهيكل الملكي الموحّد: ورق، أركان، خرطوشة، وفاصل.
///
/// الخرطوشة في رأس القسم بتحمل اسم القسم، والشاشات ما بتكتبش عنواناً
/// كبيراً بنفسها عشان الاسم ما يتكرّرش مرتين ورا بعض.
void openSection(
  BuildContext context,
  String title,
  Widget screen, {
  String? titleFont,
  double? titleSize,
  FontWeight? titleWeight,
}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => RoyalSectionScaffold(
        title: title,
        titleFont: titleFont,
        titleSize: titleSize,
        titleWeight: titleWeight,
        child: screen,
      ),
    ),
  );
}
