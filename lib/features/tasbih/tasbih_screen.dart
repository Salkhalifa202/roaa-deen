import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/brand.dart';
import '../../core/settings_controller.dart';
import '../../core/strings.dart';
import '../../core/tasbih_state.dart';

/// المسبحة: عدّاد دائري، أهداف 33 / 99 / 100 / 1000، حفظ آخر رقم،
/// اهتزاز خفيف عند الضغط، وتبديل سريع بين الوضع الفاتح والداكن.
class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> {
  bool _justCompleted = false;

  Future<void> _tap() async {
    final target = TasbihState.target.value;
    final next = await TasbihState.increment();
    final reached = target > 0 && next % target == 0;

    if (!mounted) return;
    if (reached) {
      await HapticFeedback.mediumImpact();
    } else {
      await HapticFeedback.lightImpact();
    }
    if (!mounted) return;
    setState(() => _justCompleted = reached);
    if (reached) {
      final messenger = ScaffoldMessenger.of(context);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('${S.tasbihDone} · $target'),
            duration: const Duration(seconds: 2),
          ),
        );
    }
  }

  Future<void> _reset() async {
    await HapticFeedback.selectionClick();
    await TasbihState.reset();
    if (mounted) setState(() => _justCompleted = false);
  }

  Future<void> _toggleTheme() async {
    final settings = SettingsController.instance;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    await settings.setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          S.navTasbih,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        actions: <Widget>[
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
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: <Widget>[
                  ValueListenableBuilder<int>(
                    valueListenable: TasbihState.count,
                    builder: (context, value, _) => Text(
                      '${S.tasbihSaved}: $value',
                      style: textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: _reset,
                    icon: const Icon(Icons.restart_alt_rounded, size: 18),
                    label: const Text(S.tasbihReset),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 38,
              child: ValueListenableBuilder<int>(
                valueListenable: TasbihState.phraseIndex,
                builder: (context, selected, _) => ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: S.tasbihPhrases.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final isSelected = index == selected;
                    return ChoiceChip(
                      label: Text(S.tasbihPhrases[index]),
                      selected: isSelected,
                      onSelected: (_) => TasbihState.setPhraseIndex(
                        index,
                        S.tasbihPhrases.length,
                      ),
                      labelStyle: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? theme.colorScheme.onSecondary
                            : theme.colorScheme.onSurface,
                      ),
                      selectedColor: theme.colorScheme.secondary,
                      showCheckmark: false,
                      backgroundColor: theme.colorScheme.surface,
                      side: BorderSide(color: theme.dividerColor),
                    );
                  },
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: ValueListenableBuilder<int>(
                  valueListenable: TasbihState.count,
                  builder: (context, count, _) {
                    final target = TasbihState.target.value;
                    final withinTarget = target == 0 ? 0 : count % target;
                    final progress = target == 0
                        ? 0.0
                        : (withinTarget == 0 && count > 0
                            ? 1.0
                            : withinTarget / target);
                    return GestureDetector(
                      onTap: _tap,
                      child: SizedBox(
                        width: 290,
                        height: 290,
                        child: Stack(
                          alignment: Alignment.center,
                          children: <Widget>[
                            SizedBox(
                              width: 290,
                              height: 290,
                              child: CircularProgressIndicator(
                                value: progress,
                                strokeWidth: 10,
                                strokeCap: StrokeCap.round,
                                backgroundColor:
                                    theme.colorScheme.surfaceContainerHighest,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Brand.gold,
                                ),
                              ),
                            ),
                            Container(
                              width: 244,
                              height: 244,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: theme.colorScheme.surface,
                                border: Border.all(
                                  color: isDark
                                      ? Brand.hairlineDark
                                      : Brand.hairlineLight,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    S.tasbihHint,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '$withinTarget',
                                    style: textTheme.displayLarge?.copyWith(
                                      fontSize: 82,
                                      height: 1.1,
                                      fontWeight: FontWeight.w700,
                                      color: _justCompleted
                                          ? Brand.gold
                                          : theme.colorScheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${S.tasbihTarget} $target · '
                                    '${S.tasbihSaved} $count',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  for (final value in TasbihState.targets)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ValueListenableBuilder<int>(
                        valueListenable: TasbihState.target,
                        builder: (context, selected, _) => ChoiceChip(
                          label: Text('$value'),
                          selected: selected == value,
                          onSelected: (_) => TasbihState.setTarget(value),
                          showCheckmark: false,
                          selectedColor: theme.colorScheme.secondary,
                          backgroundColor: theme.colorScheme.surface,
                          side: BorderSide(color: theme.dividerColor),
                        ),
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
