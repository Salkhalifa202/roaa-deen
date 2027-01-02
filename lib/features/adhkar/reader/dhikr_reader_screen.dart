import 'dart:math' as math;
import 'dart:io';

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/brand.dart';
import '../../../core/capture.dart';
import '../../../core/share_card_layer.dart';
import '../../../core/strings.dart';
import '../../../core/storage.dart';
import '../../../data/adhkar_repository.dart';
import '../../../data/models.dart';
import '../../../theme/app_theme.dart';
import 'adhkar_search_screen.dart';
import 'dhikr_share_card.dart';
import '../../../theme/royal_ornament.dart';


/// قارئ الأذكار: كارت واحد لكل ذكر، عدّاد دائري كبير، تنقّل، فهرس أرقام،
/// حجم خط، إظهار/إخفاء التشكيل (أذكار فقط)، مفضلة، بحث، ومشاركة كارت ذهبي.
class DhikrReaderScreen extends StatefulWidget {
  const DhikrReaderScreen({
    super.key,
    required this.repository,
    required this.categoryId,
    required this.index,
  });

  final AdhkarRepository repository;
  final String categoryId;
  final int index;

  @override
  State<DhikrReaderScreen> createState() => _DhikrReaderScreenState();
}

class _DhikrReaderScreenState extends State<DhikrReaderScreen> {
  final GlobalKey _cardKey = GlobalKey();
  final DateTime _now = DateTime.now();

  late int _categoryIndex;
  late int _itemIndex;
  double _fontSize = 24;
  bool _showTashkeel = true;
  AdhkarBook? _book;

  @override
  void initState() {
    super.initState();
    _showTashkeel = AppStorage.getBool('adhkar.tashkeel', true);
    _fontSize = AppStorage.getDouble('adhkar.fontSize') ?? 24;
    _load();
  }

  Future<void> _load() async {
    final book = await widget.repository.load();
    final catIndex = book.categories.indexWhere((c) => c.id == widget.categoryId);
    if (!mounted) return;
    setState(() {
      _book = book;
      _categoryIndex = catIndex < 0 ? 0 : catIndex;
      _itemIndex = widget.index;
    });
  }

  DhikrCategory? get _category =>
      _book == null ? null : _book!.categories[_categoryIndex];

  Dhikr? get _dhikr {
    final category = _category;
    if (category == null || category.items.isEmpty) return null;
    return category.items[_itemIndex.clamp(0, category.items.length - 1)];
  }

  int get _count {
    final category = _category;
    final dhikr = _dhikr;
    if (category == null || dhikr == null) return 0;
    return widget.repository.countFor(category.id, dhikr.id, _now);
  }

  Future<void> _tapCount() async {
    final category = _category;
    final dhikr = _dhikr;
    if (category == null || dhikr == null || dhikr.isGuidance) return;
    if (_count >= dhikr.repeat) return;
    final next = await widget.repository.increment(
      category.id,
      dhikr.id,
      dhikr.repeat,
      _now,
    );
    if (!mounted) return;
    await (next >= dhikr.repeat
        ? HapticFeedback.mediumImpact()
        : HapticFeedback.lightImpact());
    if (mounted) setState(() {});
  }

  void _step(int delta) {
    final category = _category;
    if (category == null) return;
    final next = _itemIndex + delta;
    if (next < 0 || next >= category.items.length) return;
    setState(() => _itemIndex = next);
  }

  void _stepSection(int delta) {
    final book = _book;
    if (book == null) return;
    final next = _categoryIndex + delta;
    if (next < 0 || next >= book.categories.length) return;
    setState(() {
      _categoryIndex = next;
      _itemIndex = 0;
    });
  }

  Future<void> _toggleTashkeel() async {
    setState(() => _showTashkeel = !_showTashkeel);
    await AppStorage.setBool('adhkar.tashkeel', _showTashkeel);
  }

  Future<void> _setFont(double value) async {
    final next = value.clamp(16.0, 40.0);
    setState(() => _fontSize = next);
    await AppStorage.setDouble('adhkar.fontSize', next);
  }

  Future<void> _share() async {
    final dhikr = _dhikr;
    final category = _category;
    if (dhikr == null || category == null) return;
    final bytes = await captureWidget(_cardKey);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/ruaa_dhikr_${dhikr.id}.png');
    await file.writeAsBytes(bytes);
    await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[XFile(file.path)],
        text: '${S.shareCardText} ${Brand.appNameAr}',
      ),
    );
  }

  void _openIndex() {
    final category = _category;
    if (category == null) return;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => _JumpIndex(
        book: _book!,
        categoryIndex: _categoryIndex,
        itemIndex: _itemIndex,
        repository: widget.repository,
        now: _now,
        onPick: (categoryIndex, itemIndex) => setState(() {
          _categoryIndex = categoryIndex;
          _itemIndex = itemIndex;
        }),
      ),
    );
  }

  String _display(String text) => _showTashkeel ? text : stripTashkeel(text);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final category = _category;
    final dhikr = _dhikr;

    if (category == null || dhikr == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final count = _count;
    final complete = count >= dhikr.repeat;
    final progress = dhikr.repeat == 0 ? 0.0 : (count / dhikr.repeat).clamp(0.0, 1.0);

    return Scaffold(
      appBar: royalAppBar(
        context,
        title: category.title,
        actions: <Widget>[
          IconButton(
            tooltip: S.quranSearch,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AdhkarSearchScreen(
                  repository: widget.repository,
                  onOpen: (categoryId, index) {
                    Navigator.of(context).pop();
                    setState(() {
                      _categoryIndex = _book!.categories
                          .indexWhere((c) => c.id == categoryId);
                      _itemIndex = index;
                    });
                  },
                ),
              ),
            ),
            icon: const Icon(Icons.search_rounded),
          ),
          AnimatedBuilder(
            animation: AdhkarRepository.favourites,
            builder: (context, _) {
              final fav = AdhkarRepository.favourites.contains(dhikr.id);
              return IconButton(
                tooltip: fav ? S.favouriteRemove : S.favouriteAdd,
                onPressed: () => AdhkarRepository.favourites.toggle(dhikr.id),
                icon: Icon(
                  fav ? Icons.star_rounded : Icons.star_border_rounded,
                  color: fav ? theme.colorScheme.secondary : null,
                ),
              );
            },
          ),
          IconButton(
            tooltip: S.shareCard,
            onPressed: _share,
            icon: const Icon(Icons.ios_share_rounded),
          ),
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'tashkeel') await _toggleTashkeel();
              if (value == 'bigger') await _setFont(_fontSize + 2);
              if (value == 'smaller') await _setFont(_fontSize - 2);
              if (value == 'index') _openIndex();
            },
            itemBuilder: (context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'tashkeel',
                child: Text(_showTashkeel ? S.hideTashkeel : S.showTashkeel),
              ),
              PopupMenuItem<String>(value: 'bigger', child: Text(S.textBigger)),
              PopupMenuItem<String>(value: 'smaller', child: Text(S.textSmaller)),
              PopupMenuItem<String>(value: 'index', child: Text(S.jumpIndex)),
            ],
          ),
        ],
      ),
      body: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned.fill(
            child: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
              child: Row(
                children: <Widget>[
                  IconButton(
                    onPressed: _categoryIndex > 0 ? () => _stepSection(-1) : null,
                    icon: const Icon(Icons.chevron_right_rounded),
                    tooltip: S.prevSection,
                  ),
                  Expanded(
                    child: Text(
                      '${S.sectionWord} ${_categoryIndex + 1} / ${_book!.categories.length}',
                      textAlign: TextAlign.center,
                      style: textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _categoryIndex < _book!.categories.length - 1
                        ? () => _stepSection(1)
                        : null,
                    icon: const Icon(Icons.chevron_left_rounded),
                    tooltip: S.nextSection,
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
                    child: Column(
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Text(
                              '${_itemIndex + 1} / ${category.items.length}',
                              style: textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const Spacer(),
                            if (dhikr.isGuidance)
                              Text(
                                S.guidance,
                                style: textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.secondary,
                                ),
                              )
                            else
                              Text(
                                '×${dhikr.repeat}',
                                style: textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Text(
                                _display(dhikr.text),
                                textDirection: TextDirection.rtl,
                                style: TextStyle(
                                  fontFamily: AppTheme.adhkarFont,
                                  // الحركات والرموز (ﷺ و۝) مش كلها في Scheherazade، فـAmiri
                                  // احتياطي بيمنع المربع الأسود.
                                  fontFamilyFallback: const <String>[AppTheme.textFont],
                                  fontSize: _fontSize,
                                  height: 2.0,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (dhikr.attribution != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              '${S.adhkarSource}: ${dhikr.attribution}',
                              textAlign: TextAlign.center,
                              style: textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                height: 1.6,
                              ),
                            ),
                          ),
                        if (category.source != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              category.subtitle ?? S.digitalCopyNote,
                              textAlign: TextAlign.center,
                              style: textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontSize: 10,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: <Widget>[
                  IconButton.filledTonal(
                    onPressed: _itemIndex > 0 ? () => _step(-1) : null,
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: _tapCount,
                      child: SizedBox(
                        height: 92,
                        child: Stack(
                          alignment: Alignment.center,
                          children: <Widget>[
                            SizedBox(
                              width: 92,
                              height: 92,
                              child: CircularProgressIndicator(
                                value: dhikr.isGuidance ? 0 : progress,
                                strokeWidth: 7,
                                strokeCap: StrokeCap.round,
                                backgroundColor:
                                    theme.colorScheme.surfaceContainerHighest,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  theme.colorScheme.secondary,
                                ),
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  dhikr.isGuidance ? '—' : '$count',
                                  style: textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: complete
                                        ? theme.colorScheme.secondary
                                        : theme.colorScheme.onSurface,
                                  ),
                                ),
                                if (!dhikr.isGuidance)
                                  Text(
                                    '/ ${dhikr.repeat}',
                                    style: textTheme.labelSmall?.copyWith(
                                      color:
                                          theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filledTonal(
                    onPressed: _itemIndex < category.items.length - 1
                        ? () => _step(1)
                        : null,
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    onPressed: _openIndex,
                    tooltip: S.jumpIndex,
                    icon: const Icon(Icons.grid_view_rounded),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
            ),
          // الكارت الذهبي بيتصوّر من الشجرة نفسها، مش من رسم منفصل.
          ShareCardLayer(
            boundaryKey: _cardKey,
            child: DhikrShareCard(
              dhikr: dhikr,
              categoryTitle: category.title,
            ),
          ),
        ],
      ),
    );
  }
}

/// إزالة التشكيل للعرض فقط (الأذكار فقط — النص القرآني لا يُمس).
String stripTashkeel(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    if ((rune >= 0x0610 && rune <= 0x061A) ||
        (rune >= 0x064B && rune <= 0x065F) ||
        rune == 0x0670 ||
        (rune >= 0x06D6 && rune <= 0x06ED)) {
      continue;
    }
    buffer.writeCharCode(rune);
  }
  return buffer.toString();
}

class _JumpIndex extends StatelessWidget {
  const _JumpIndex({
    required this.book,
    required this.categoryIndex,
    required this.itemIndex,
    required this.repository,
    required this.now,
    required this.onPick,
  });

  final AdhkarBook book;
  final int categoryIndex;
  final int itemIndex;
  final AdhkarRepository repository;
  final DateTime now;
  final void Function(int categoryIndex, int itemIndex) onPick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final category = book.categories[categoryIndex];
    return SizedBox(
      height: math.min(380, MediaQuery.sizeOf(context).height * 0.60),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              S.jumpIndex,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 6,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemCount: category.items.length,
              itemBuilder: (context, index) {
                final dhikr = category.items[index];
                final done = repository.countFor(category.id, dhikr.id, now) >=
                    dhikr.repeat;
                final selected = index == itemIndex;
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    onPick(categoryIndex, index);
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? theme.colorScheme.secondary
                          : done
                              ? theme.colorScheme.secondary.withValues(alpha: 0.15)
                              : theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${index + 1}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? theme.colorScheme.onSecondary
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(),
          SizedBox(
            height: 64,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: book.categories.length,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                child: ChoiceChip(
                  label: Text(book.categories[index].title),
                  selected: index == categoryIndex,
                  showCheckmark: false,
                  onSelected: (_) {
                    onPick(index, 0);
                    Navigator.of(context).pop();
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
