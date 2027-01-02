import 'package:material_ui/material_ui.dart';

import '../../core/strings.dart';
import '../../data/adhkar_repository.dart';
import '../../data/models.dart';
import '../../theme/app_theme.dart';
import '../../theme/royal_ornament.dart';
import 'reader/dhikr_reader_screen.dart';
import 'favourites_screen.dart';
import '../../core/arabic_digits.dart';

/// قائمة الأذكار: تبويب لكل قسم في ملف المستخدم (صباح، مساء، بعد الصلاة،
/// نوم، استيقاظ، سفر)، وعدّاد لكل ذكر، ومفضلة.
class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key, this.initialCategoryId, this.repository});

  /// يفتح تبويبًا معيّنًا مباشرة (morning / evening / …).
  final String? initialCategoryId;

  /// يُمرَّر في الاختبارات فقط؛ التطبيق بيستخدم المستودع الافتراضي.
  final AdhkarRepository? repository;

  @override
  State<AdhkarScreen> createState() => AdhkarScreenState();
}

class AdhkarScreenState extends State<AdhkarScreen>
    with TickerProviderStateMixin {
  late final AdhkarRepository _repository =
      widget.repository ?? AdhkarRepository();
  AdhkarBook? _book;

  /// القسم المفتوح. الأذكار عندها ١٤٠ قسم، فالشريط الأفقي ما كانش يصلح:
  /// بقى اختيار قسم من قائمة كاملة بدل تاب بيقطع آخر اسم عند حد الشاشة.
  int _selected = 0;
  final DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final book = await _repository.load();
    if (!mounted) return;
    final initial = widget.initialCategoryId == null
        ? 0
        : book.categories
            .indexWhere((c) => c.id == widget.initialCategoryId)
            .clamp(0, book.categories.length - 1);
    setState(() {
      _book = book;
      _selected = initial;
    });
  }

  /// تستخدمها الشاشة الرئيسية لفتح قسم معيّن مباشرة.
  void selectPeriod(String categoryId) {
    final book = _book;
    if (book == null) return;
    final index = book.categories.indexWhere((c) => c.id == categoryId);
    if (index >= 0) setState(() => _selected = index);
  }

  /// قائمة الأقسام كلها في شيت واحد مع بحث: ١٤٠ قسم ما ينفعش يبقوا شريط
  /// أفقي، وآخر اسم فيه كان بيتقطع عند حد الشاشة.
  Future<void> _pickCategory(AdhkarBook book) async {
    final int? picked = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: RoyalPalette.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (BuildContext sheetContext) => _CategorySheet(
        categories: book.categories,
        selected: _selected,
      ),
    );
    if (picked != null && mounted) setState(() => _selected = picked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final book = _book;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
            child: Row(
              children: <Widget>[
                const Spacer(),
                AnimatedBuilder(
                  animation: AdhkarRepository.favourites,
                  builder: (context, _) => TextButton.icon(
                    onPressed: book == null
                        ? null
                        : () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => FavouritesScreen(
                                  repository: _repository,
                                ),
                              ),
                            ),
                    icon: const Icon(Icons.star_rounded, size: 18),
                    label: Text(
                      '${S.favourites} '
                      '${arabicNumber(AdhkarRepository.favourites.length)}',
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (book?.source != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.menu_book_outlined,
                    size: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '${S.adhkarSourceLine} ${book!.source}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          S.adhkarSourceNote,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.85),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (book == null)
            const Expanded(
              child: Center(child: CircularProgressIndicator()),
            )
          else ...<Widget>[
            _CategoryPicker(
              title: book.categories[_selected].title,
              subtitle: book.categories[_selected].subtitle,
              index: _selected,
              total: book.categories.length,
              done: _repository.doneCount(
                book.categories[_selected],
                book.categories[_selected].id,
                _now,
              ),
              itemCount: book.categories[_selected].items.length,
              onTap: () => _pickCategory(book),
            ),
            Expanded(
              child: _CategoryList(
                // مفتاح مربوط بالقسم: تغيير القسم يعيد بناء القائمة من أولها
                // بدل ما تفضل على موضع السكرول القديم.
                key: ValueKey<int>(_selected),
                category: book.categories[_selected],
                repository: _repository,
                now: _now,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryList extends StatefulWidget {
  const _CategoryList({
    super.key,
    required this.category,
    required this.repository,
    required this.now,
  });

  final DhikrCategory category;
  final AdhkarRepository repository;
  final DateTime now;

  @override
  State<_CategoryList> createState() => _CategoryListState();
}

class _CategoryListState extends State<_CategoryList> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final category = widget.category;


    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      itemCount: category.items.length,
      itemBuilder: (context, index) {
        final dhikr = category.items[index];
        final count = widget.repository.countFor(
          category.id,
          dhikr.id,
          widget.now,
        );
        final complete = count >= dhikr.repeat;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: RoyalCard(
            radius: 18,
            onTap: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => DhikrReaderScreen(
                      repository: widget.repository,
                      categoryId: category.id,
                      index: index,
                    ),
                  ),
                );
                if (mounted) setState(() {});
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          width: 26,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: complete
                                ? theme.colorScheme.secondary
                                    .withValues(alpha: 0.2)
                                : theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: dhikr.isGuidance
                              ? Icon(
                                  Icons.menu_book_outlined,
                                  size: 15,
                                  color: theme.colorScheme.onSurfaceVariant,
                                )
                              : complete
                                  ? Icon(
                                      Icons.check_rounded,
                                      size: 15,
                                      color: theme.colorScheme.secondary,
                                    )
                                  : Text(
                                      arabicNumber(index + 1),
                                      style: theme.textTheme.labelSmall,
                                    ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          dhikr.isGuidance
                              ? S.guidance
                              : '×${arabicNumber(dhikr.repeat)}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const Spacer(),
                        if (!dhikr.isGuidance)
                          Text(
                            '${arabicNumber(count)} من ${arabicNumber(dhikr.repeat)}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        const SizedBox(width: 4),
                        AnimatedBuilder(
                          animation: AdhkarRepository.favourites,
                          builder: (context, _) {
                            final fav = AdhkarRepository.favourites
                                .contains(dhikr.id);
                            return IconButton(
                              visualDensity: VisualDensity.compact,
                              iconSize: 18,
                              tooltip: fav ? S.favouriteRemove : S.favouriteAdd,
                              onPressed: () => AdhkarRepository.favourites
                                  .toggle(dhikr.id),
                              icon: Icon(
                                fav
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                color: fav
                                    ? theme.colorScheme.secondary
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      dhikr.text,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.rtl,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontFamily: AppTheme.adhkarFont,
                        // الحركات والرموز (ﷺ و۝) مش كلها في Scheherazade، فـAmiri
                        // احتياطي بيمنع المربع الأسود.
                        fontFamilyFallback: const <String>[AppTheme.textFont],
                        fontSize: 19,
                        height: 1.8,
                      ),
                    ),
                  ],
                ),
              ),
          ),
        );
      },
    );
  }
}


/// سطر اختيار القسم: اسم القسم الحالي، رقمه من الإجمالي، وسهم يفتح القائمة.
class _CategoryPicker extends StatelessWidget {
  const _CategoryPicker({
    required this.title,
    required this.subtitle,
    required this.index,
    required this.total,
    required this.done,
    required this.itemCount,
    required this.onTap,
  });

  final String title;
  final String? subtitle;
  final int index;
  final int total;
  final int done;
  final int itemCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color gold = RoyalPalette.goldFor(context);
    final double progress = itemCount == 0 ? 0 : done / itemCount;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: <Color>[Color(0xFF0C3A2F), Color(0xFF14523F)],
            ),
            border: Border.all(color: gold.withValues(alpha: 0.45)),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.16),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: <Widget>[
                // وهج ذهبي على الطرف الشمال، بنفس لغة شاشة الأذان.
                PositionedDirectional(
                  start: -40,
                  top: -30,
                  bottom: -30,
                  width: 170,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: <Color>[
                          gold.withValues(alpha: 0.40),
                          gold.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.menu_book_rounded,
                            size: 18,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${arabicNumber(index + 1)} من ${arabicNumber(total)}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                          Icon(
                            Icons.expand_more_rounded,
                            size: 22,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ],
                      ),
                      if (subtitle != null) ...<Widget>[
                        const SizedBox(height: 3),
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.75),
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 6,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.22),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  gold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '${arabicNumber(done)} من ${arabicNumber(itemCount)}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.92),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategorySheet extends StatefulWidget {
  const _CategorySheet({required this.categories, required this.selected});

  final List<DhikrCategory> categories;
  final int selected;

  @override
  State<_CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends State<_CategorySheet> {
  String _query = '';

  /// تبسيط النص للبحث: نشيل التشكيل والتطويل، ونوحّد الألف والياء والتاء
  /// المربوطة، عشان «الاستيقاظ» تتلاقى مكتوبة بأي شكل.
  static String _plain(String input) {
    final StringBuffer out = StringBuffer();
    for (final int rune in input.runes) {
      if (rune >= 0x064B && rune <= 0x0652) continue; // تشكيل
      if (rune == 0x0670 || rune == 0x0640) continue; // ألف خنجرية وتطويل
      switch (rune) {
        case 0x0623:
        case 0x0625:
        case 0x0622:
          out.writeCharCode(0x0627);
        case 0x0629:
          out.writeCharCode(0x0647);
        case 0x0649:
          out.writeCharCode(0x064A);
        default:
          out.writeCharCode(rune);
      }
    }
    return out.toString();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final String query = _plain(_query.trim());
    final List<int> matches = <int>[
      for (var i = 0; i < widget.categories.length; i++)
        if (query.isEmpty || _plain(widget.categories[i].title).contains(query))
          i,
    ];
    return SafeArea(
      top: false,
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.78,
        child: Column(
          children: <Widget>[
            const SizedBox(height: 10),
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: RoyalPalette.gold.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
              child: TextField(
                onChanged: (String value) => setState(() => _query = value),
                style: theme.textTheme.bodyMedium,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  hintText: 'ابحث في الأقسام',
                  prefixIcon: Icon(Icons.search_rounded, size: 20),
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: matches.length,
                itemBuilder: (BuildContext context, int i) {
                  final int index = matches[i];
                  final bool current = index == widget.selected;
                  return ListTile(
                    dense: true,
                    title: Text(
                      widget.categories[index].title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight:
                            current ? FontWeight.w700 : FontWeight.w500,
                        color: current ? RoyalPalette.teal : null,
                      ),
                    ),
                    trailing: current
                        ? Icon(
                            Icons.check_rounded,
                            size: 18,
                            color: RoyalPalette.goldDeep,
                          )
                        : null,
                    onTap: () => Navigator.of(context).pop(index),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
