import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/strings.dart';
import '../../theme/app_theme.dart';
import '../../data/adhkar_repository.dart';
import '../../data/models.dart';
import '../../core/arabic_digits.dart';
import '../../theme/royal_ornament.dart';

/// شاشة الذكر الواحد: النص كامل، المصدر، والعدّاد التفاعلي.
class DhikrDetailScreen extends StatefulWidget {
  const DhikrDetailScreen({
    super.key,
    required this.repository,
    required this.category,
    required this.initialIndex,
  });

  final AdhkarRepository repository;
  final DhikrCategory category;
  final int initialIndex;

  @override
  State<DhikrDetailScreen> createState() => _DhikrDetailScreenState();
}

class _DhikrDetailScreenState extends State<DhikrDetailScreen> {
  late int _index;
  final DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  Dhikr get _dhikr => widget.category.items[_index];

  Future<void> _tap() async {
    final count = widget.repository.countFor(
      widget.category.id,
      _dhikr.id,
      _now,
    );
    if (count >= _dhikr.repeat) return;
    final next = await widget.repository.increment(
      widget.category.id,
      _dhikr.id,
      _dhikr.repeat,
      _now,
    );
    if (!mounted) return;
    if (next >= _dhikr.repeat) {
      await HapticFeedback.mediumImpact();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(S.adhkarDone), duration: const Duration(seconds: 1)),
        );
    } else {
      await HapticFeedback.lightImpact();
    }
    if (mounted) setState(() {});
  }

  Future<void> _reset() async {
    await widget.repository.reset(widget.category.id, _dhikr.id, _now);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final count = widget.repository.countFor(
      widget.category.id,
      _dhikr.id,
      _now,
    );
    final complete = count >= _dhikr.repeat;
    final hasNext = _index + 1 < widget.category.items.length;

    return Scaffold(
      appBar: royalAppBar(
        context,
        title: widget.category.title,
        actions: <Widget>[
          AnimatedBuilder(
            animation: AdhkarRepository.favourites,
            builder: (context, _) {
              final fav = AdhkarRepository.favourites.contains(_dhikr.id);
              return IconButton(
                tooltip: fav ? S.favouriteRemove : S.favouriteAdd,
                onPressed: () => AdhkarRepository.favourites.toggle(_dhikr.id),
                icon: Icon(
                  fav ? Icons.star_rounded : Icons.star_border_rounded,
                  color: fav ? theme.colorScheme.secondary : null,
                ),
              );
            },
          ),
          IconButton(
            tooltip: S.adhkarReset,
            onPressed: _reset,
            icon: const Icon(Icons.restart_alt_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Text(
                        '${arabicNumber(_index + 1)} / '
                        '${arabicNumber(widget.category.items.length)}',
                        style: textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.secondary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${S.adhkarRepeat} ×'
                          '${arabicNumber(_dhikr.repeat)}',
                          style: textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.secondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _dhikr.text,
                    textDirection: TextDirection.rtl,
                    style: textTheme.bodyLarge?.copyWith(
                      fontFamily: AppTheme.adhkarFont,
                      // الحركات والرموز (ﷺ و۝) مش كلها في Scheherazade، فـAmiri
                      // احتياطي بيمنع المربع الأسود.
                      fontFamilyFallback: const <String>[AppTheme.textFont],
                      fontSize: 24,
                      height: 2.0,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  if (_dhikr.virtue != null) ...<Widget>[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Icon(
                            Icons.auto_awesome_outlined,
                            size: 16,
                            color: theme.colorScheme.secondary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _dhikr.virtue!,
                              style: textTheme.bodySmall?.copyWith(height: 1.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (_dhikr.source != null) ...<Widget>[
                    const SizedBox(height: 16),
                    Text(
                      '${S.adhkarSource}: ${_dhikr.source}',
                      style: textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.6,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (!_dhikr.isGuidance)
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
              child: Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Text(
                        '${arabicNumber(count)} من ${arabicNumber(_dhikr.repeat)}',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: _dhikr.repeat == 0
                                ? 0
                                : count / _dhikr.repeat,
                            minHeight: 8,
                            backgroundColor:
                                theme.colorScheme.surfaceContainerHighest,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              theme.colorScheme.secondary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: complete ? null : _tap,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Icon(
                            complete
                                ? Icons.check_circle_rounded
                                : Icons.touch_app_rounded,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            complete ? S.adhkarDone : S.adhkarTapToCount,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: complete
                                  ? theme.colorScheme.onSurfaceVariant
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (complete && hasNext) ...<Widget>[
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => setState(() => _index += 1),
                        child: const Text('الذكر التالي'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (_dhikr.isGuidance)
              Container(
                margin: const EdgeInsets.fromLTRB(22, 0, 22, 22),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.menu_book_outlined,
                      size: 18,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        S.guidanceNote,
                        style: textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.7,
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