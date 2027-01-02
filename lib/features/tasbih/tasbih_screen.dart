import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import '../../core/notifications.dart';
import '../../core/brand.dart';
import '../../core/settings_controller.dart';
import '../../core/strings.dart';
import '../../core/tasbih_state.dart';
import 'dhikr_library_screen.dart';
import 'misbaha_painter.dart';
import 'tasbih_materials.dart';
import 'tasbih_dhikr_library.dart';
import 'tasbih_stats.dart';
import 'tasbih_stats_screen.dart';
import 'tasbih_texts.dart';

/// المسبحة شبه المجسمة: عنقود ٣٣ حبة مرسوم بالكود بإضاءة ليلية، والتسبيح
/// بلمس الشاشة أو بأزرار الصوت في الجهاز، مع مكتبة الأذكار والإحصائيات.
class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key, this.now, this.numeralFamily = 'Cairo'});

  /// وقت ثابت في الاختبارات عشان صور الإحصائيات ما تتغيّرش.
  final DateTime? now;

  /// خط أرقام العدّاد. الافتراضي Cairo — بيتغيّر لعرض عينات الخطوط بس.
  final String numeralFamily;

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> {
  bool _reached = false;

  DateTime get _now => widget.now ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    TasbihStats.ensureLoaded(_now);
    // أزرار الصوت في الجهاز بتسبّح زي لمس الشاشة.
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.audioVolumeUp ||
        key == LogicalKeyboardKey.audioVolumeDown) {
      _tap();
      return true;
    }
    return false;
  }

  Future<void> _tap() async {
    final int target = TasbihState.target.value;
    final int next = TasbihState.count.value + 1;
    final bool reached = target > 0 && next % target == 0;

    // الردّ الأول: اللمسة والكليك بيتنفّذوا قبل أي كتابة على الديسك.
    // `increment` بيكتب مرتين (العدّ + الإحصائية)؛ لو استنينا الكتابة،
    // الضغط السريع بيبطّأ والخرزة بتفصل عن الصباع.
    if (TasbihState.haptic.value) {
      unawaited(reached
          ? HapticFeedback.mediumImpact()
          : HapticFeedback.selectionClick());
    }
    if (TasbihState.sound.value) {
      unawaited(SystemSound.play(SystemSoundType.click));
    }
    if (!mounted) return;
    setState(() => _reached = reached);

    try {
      await TasbihState.increment();
    } catch (_) {
      if (!mounted) return;
      final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(TasbihTexts.saveFailed),
          duration: const Duration(seconds: 3),
        ));
      return;
    }

    if (!mounted) return;
    if (reached) {
      final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '${TasbihTexts.targetReached} · ${arabicNumber(target)}',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
    }
  }

  Future<void> _reset() async {
    if (TasbihState.haptic.value) await HapticFeedback.selectionClick();
    await TasbihState.reset();
    if (mounted) setState(() => _reached = false);
  }

  Future<void> _toggleTheme() async {
    final SettingsController settings = SettingsController.instance;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    await settings.setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark);
  }

  Future<void> _openLibrary() async {
    final TasbihDhikr? picked = await Navigator.of(context).push<TasbihDhikr>(
      MaterialPageRoute<TasbihDhikr>(
        builder: (_) => const DhikrLibraryScreen(),
      ),
    );
    if (picked != null) {
      await TasbihState.setDhikr(picked);
      if (mounted) setState(() => _reached = false);
    }
  }

  /// التذكير اليومي: مفتاح ووقت، في ورقة جوه شاشة المسبحة.
  Future<void> _openReminder() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const ReminderSheet(),
    );
    if (mounted) setState(() {});
  }

  Future<void> _pickMaterial() async {
    final TasbihMaterial? picked = await showModalBottomSheet<TasbihMaterial>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext context) => MaterialSheet(
        selected: TasbihState.material.value,
        dark: Theme.of(context).brightness == Brightness.dark,
      ),
    );
    if (picked == null) return;
    await TasbihState.setMaterial(picked);
    if (mounted) setState(() {});
  }

  void _openStats() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => TasbihStatsScreen(now: _now)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final TasbihMaterial material = TasbihState.material.value;

    return Scaffold(
      backgroundColor: isDark ? Brand.ink : Brand.cream,
      // الخلفية بترسم على الشاشة كلها تحت شريط العنوان، فما يبقاش فيه
      // خط فاصل بين الشريط والتدرّج.
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          S.navTasbih,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: <Widget>[
          IconButton(
            tooltip: TasbihTexts.library,
            onPressed: _openLibrary,
            icon: const Icon(Icons.menu_book_rounded),
          ),
          IconButton(
            tooltip: TasbihTexts.reminder,
            onPressed: _openReminder,
            icon: ValueListenableBuilder<String>(
              valueListenable: TasbihState.reminder,
              builder: (BuildContext context, String value, _) => Icon(
                value.isEmpty
                    ? Icons.notifications_none_rounded
                    : Icons.notifications_active_rounded,
              ),
            ),
          ),
          IconButton(
            tooltip: TasbihTexts.material,
            onPressed: _pickMaterial,
            icon: const Icon(Icons.brush_rounded),
          ),
          IconButton(
            tooltip: TasbihTexts.stats,
            onPressed: _openStats,
            icon: const Icon(Icons.insights_rounded),
          ),
          IconButton(
            tooltip: isDark ? S.themeLight : S.themeDark,
            onPressed: _toggleTheme,
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: CustomPaint(
        painter: TasbihNightPainter(material: material, dark: isDark),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(top: kToolbarHeight),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _tap,
              child: Column(
                children: <Widget>[
                  Expanded(
                    child: ValueListenableBuilder<int>(
                      valueListenable: TasbihState.count,
                      builder: (BuildContext context, int count, _) {
                        final int target = TasbihState.target.value;
                        final int within = target > 0 ? count % target : count;
                        return _MisbahaView(
                          count: count,
                          within: within,
                          target: target,
                          reached: _reached,
                          dark: isDark,
                          dhikr: TasbihState.dhikr,
                          material: material,
                          numeralFamily: widget.numeralFamily,
                        );
                      },
                    ),
                  ),
                  _Controls(
                    onReset: _reset,
                    onSound: () =>
                        TasbihState.setSound(!TasbihState.sound.value),
                    onHaptic: () =>
                        TasbihState.setHaptic(!TasbihState.haptic.value),
                  ),
                  _Targets(),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// العنقود نفسه: الرسم + الرقم والذكر في وسط الحلقة.
class _MisbahaView extends StatelessWidget {
  const _MisbahaView({
    required this.count,
    required this.within,
    required this.target,
    required this.reached,
    required this.dark,
    required this.dhikr,
    required this.material,
    this.numeralFamily = 'Cairo',
  });

  final int count;
  final int within;
  final int target;
  final bool reached;
  final bool dark;
  final TasbihDhikr dhikr;
  final TasbihMaterial material;
  final String numeralFamily;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color ink = dark ? const Color(0xFFF2EFE7) : const Color(0xFF1B1A17);
    final Color gold = dark ? Brand.goldBright : Brand.goldDeep;
    final int lit = count == 0 ? 0 : ((count - 1) % 33) + 1;
    final double progress = target > 0 ? within / target : 0;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        // الحلقة قريبة من دايرة: المسبحة في اليد دايرة أو بيضاوية خفيفة،
        // مش ممدودة رأسيًا. العرض هو اللي بيحدد الحجم.
        final double loopHeight = math.min(
          math.max(220, constraints.maxHeight - 40),
          constraints.maxWidth * 0.94,
        );
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            SizedBox(
              width: constraints.maxWidth,
              height: loopHeight,
              child: CustomPaint(
                painter: MisbahaPainter(
                  lit: lit,
                  beadCount: 33,
                  material: material,
                  dark: dark,
                ),
                child: Align(
                  alignment: const Alignment(0, 0.06),
                  child: SizedBox(
                    width: constraints.maxWidth * 0.54,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          dhikr.text,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            // ١٫٨ مش ذوق: التشكيل الكامل محتاج مساحة فوق
                            // الحرف، وأقل من كده الشدّة والضمّة بيتقصّوا.
                            fontSize: 20,
                            height: 1.8,
                            fontWeight: FontWeight.w700,
                            color: reached ? gold : ink,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          arabicNumber(within),
                          style: TextStyle(
                            fontFamily: numeralFamily,
                            fontSize: 80,
                            height: 1.05,
                            fontWeight: FontWeight.w700,
                            color: reached ? gold : ink,
                            shadows: <Shadow>[
                              Shadow(
                                color: Colors.black.withValues(
                                  alpha: dark ? 0.55 : 0.12,
                                ),
                                blurRadius: 18,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${TasbihTexts.ofTarget} ${arabicNumber(target)}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            letterSpacing: 0.4,
                          ),
                        ),
                        // الجولات: كل مرة يكمّل الهدف بتزيد واحدة. العدد
                        // الكلي هو اللي بيتحفظ، فالجولات بتتحسب منه.
                        if (target > 0 && count >= target) ...<Widget>[
                          const SizedBox(height: 2),
                          Text(
                            '${TasbihTexts.rounds} ${arabicNumber(count ~/ target)}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.secondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: SizedBox(
                            width: 96,
                            height: 3,
                            child: LinearProgressIndicator(
                              value: progress,
                              backgroundColor: theme
                                  .colorScheme
                                  .onSurfaceVariant
                                  .withValues(alpha: 0.22),
                              valueColor: AlwaysStoppedAnimation<Color>(gold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              TasbihTexts.hint,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 22),
            const _QuickStats(),
          ],
        );
      },
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.onReset,
    required this.onSound,
    required this.onHaptic,
  });

  final Future<void> Function() onReset;
  final Future<void> Function() onSound;
  final Future<void> Function() onHaptic;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: <Widget>[
          _ControlButton(
            icon: Icons.restart_alt_rounded,
            label: TasbihTexts.reset,
            onTap: onReset,
          ),
          ValueListenableBuilder<bool>(
            valueListenable: TasbihState.sound,
            builder: (BuildContext context, bool on, _) => _ControlButton(
              icon: on ? Icons.volume_up_rounded : Icons.volume_off_rounded,
              label: TasbihTexts.sound,
              on: on,
              onTap: onSound,
            ),
          ),
          ValueListenableBuilder<bool>(
            valueListenable: TasbihState.haptic,
            builder: (BuildContext context, bool on, _) => _ControlButton(
              icon: Icons.vibration,
              label: TasbihTexts.haptic,
              on: on,
              onTap: onHaptic,
            ),
          ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.on,
  });

  final IconData icon;
  final String label;
  final Future<void> Function() onTap;
  final bool? on;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool active = on ?? true;
    final Color color = on == null
        ? theme.colorScheme.onSurfaceVariant
        : (active
              ? (theme.brightness == Brightness.dark
                    ? Brand.goldBright
                    : Brand.goldDeep)
              : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.55));

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 21, color: color),
            const SizedBox(height: 3),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _Targets extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ValueListenableBuilder<int>(
      valueListenable: TasbihState.target,
      builder: (BuildContext context, int selected, _) {
        final Set<int> values = <int>{...TasbihState.targets, selected};
        final List<int> sorted = values.toList()..sort();
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              for (final int value in sorted)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(arabicNumber(value)),
                    selected: selected == value,
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.w700,
                      color: selected == value
                          ? theme.colorScheme.onSecondary
                          : theme.colorScheme.onSurface,
                    ),
                    onSelected: (_) => TasbihState.setTarget(value),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// ثلاثة أرقام سريعة تحت العنقود: اليوم، والسلسلة، والإجمالي.
class _QuickStats extends StatelessWidget {
  const _QuickStats();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color gold = isDark ? Brand.goldBright : Brand.goldDeep;

    Widget pill(IconData icon, String label, ValueNotifier<int> value,
        {String? suffix}) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.14),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 13, color: gold),
            const SizedBox(width: 5),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10.5,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 4),
            ValueListenableBuilder<int>(
              valueListenable: value,
              builder: (BuildContext context, int v, _) => Text(
                suffix == null ? arabicNumber(v) : '$v $suffix',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        pill(Icons.today_rounded, TasbihTexts.today, TasbihStats.today),
        const SizedBox(width: 8),
        pill(Icons.local_fire_department_rounded, TasbihTexts.streak,
            TasbihStats.streak),
        const SizedBox(width: 8),
        pill(Icons.functions_rounded, TasbihTexts.total, TasbihStats.total),
      ],
    );
  }
}
/// ورقة اختيار الخامة: أربع خامات، كل واحدة بمعاينة صغيرة لألوان حباتها.
class MaterialSheet extends StatelessWidget {
  const MaterialSheet({super.key, required this.selected, required this.dark});

  final TasbihMaterial selected;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color gold = dark ? Brand.goldBright : Brand.goldDeep;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.palette_rounded, size: 17, color: gold),
                const SizedBox(width: 8),
                Text(
                  TasbihTexts.material,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              TasbihTexts.materialHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            for (final TasbihMaterial material in TasbihMaterial.values)
              _MaterialRow(
                material: material,
                selected: material == selected,
                dark: dark,
                onTap: () => Navigator.of(context).pop(material),
              ),
          ],
        ),
      ),
    );
  }
}

class _MaterialRow extends StatelessWidget {
  const _MaterialRow({
    required this.material,
    required this.selected,
    required this.dark,
    required this.onTap,
  });

  final TasbihMaterial material;
  final bool selected;
  final bool dark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color gold = dark ? Brand.goldBright : Brand.goldDeep;
    // المعاينة بتعرض لون الحبة نفسها: «أسود ملكي» حبته داكنة، والباقي
    // لون جسم الحبة (رخام/زمرد/خشب) — مش لمعة الحبة المعدودة الذهبية.
    final BeadColors bead = material == TasbihMaterial.royalOnyx
        ? material.palette(dark: true).unlit
        : material.palette(dark: true).lit;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: selected ? gold.withValues(alpha: 0.10) : null,
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(-0.35, -0.4),
                  radius: 1.1,
                  colors: <Color>[bead.highlight, bead.mid, bead.low],
                  stops: const <double>[0.0, 0.42, 1.0],
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: dark ? 0.5 : 0.18),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    material.label,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: selected ? gold : theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    material.description,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (selected) Icon(Icons.check_circle_rounded, size: 20, color: gold),
          ],
        ),
      ),
    );
  }
}

/// ورقة التذكير اليومي: مفتاح + وقت. إذن الإشعارات بيتطلب وقت التفعيل بس.
class ReminderSheet extends StatefulWidget {
  const ReminderSheet({super.key});

  @override
  State<ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<ReminderSheet> {
  bool _busy = false;

  Future<void> _toggle(bool on) async {
    if (_busy) return;
    setState(() => _busy = true);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    if (!on) {
      await TasbihState.setReminder('');
      if (mounted) setState(() => _busy = false);
      return;
    }
    // الإذن بيتطلب هنا، وقت ما المستخدم بيفعّل التذكير — مش أول ما يفتح التطبيق.
    final bool granted = await NotificationBridge.requestNotifications();
    if (!granted) {
      messenger.showSnackBar(
        const SnackBar(content: Text(TasbihTexts.reminderDenied)),
      );
      if (mounted) setState(() => _busy = false);
      return;
    }
    final String value = TasbihState.reminder.value.isEmpty
        ? '08:00'
        : TasbihState.reminder.value;
    await TasbihState.setReminder(value);
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _pickTime() async {
    final String current = TasbihState.reminder.value.isEmpty
        ? '08:00'
        : TasbihState.reminder.value;
    final List<String> parts = current.split(':');
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.tryParse(parts[0]) ?? 8,
        minute: parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0,
      ),
    );
    if (picked == null) return;
    final String value =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    await TasbihState.setReminder(value);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color gold = isDark ? Brand.goldBright : Brand.goldDeep;
    final String value = TasbihState.reminder.value;
    final bool on = value.isNotEmpty;
    final List<String> parts = (on ? value : '08:00').split(':');
    final int hour = int.tryParse(parts[0]) ?? 8;
    final int minute = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    final String label =
        '${arabicNumber(hour % 12 == 0 ? 12 : hour % 12)}:${arabicNumber(minute).padLeft(2, '٠')}';

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.notifications_active_rounded, size: 18, color: gold),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    TasbihTexts.reminder,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Switch(
                  value: on,
                  onChanged: _busy ? null : _toggle,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              TasbihTexts.reminderHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 14),
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: on ? _pickTime : null,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: gold.withValues(alpha: on ? 0.10 : 0.04),
                  border: Border.all(color: gold.withValues(alpha: 0.30)),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(Icons.schedule_rounded, size: 18, color: gold),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        TasbihTexts.reminderTime,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    Text(
                      on ? '$label · ${hour < 12 ? 'صباحًا' : 'مساءً'}' : TasbihTexts.off,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: gold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
