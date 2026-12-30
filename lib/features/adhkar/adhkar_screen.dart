import 'package:material_ui/material_ui.dart';

import '../../core/strings.dart';
import '../../data/adhkar_repository.dart';
import '../../data/models.dart';
import '../../theme/app_theme.dart';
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
  TabController? _tabs;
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
      _tabs = TabController(
        length: book.categories.length,
        initialIndex: initial,
        vsync: this,
      );
    });
  }

  @override
  void dispose() {
    _tabs?.dispose();
    super.dispose();
  }

  /// تستخدمها الشاشة الرئيسية لفتح تبويب معيّن مباشرة.
  void selectPeriod(String categoryId) {
    final book = _book;
    final tabs = _tabs;
    if (book == null || tabs == null) return;
    final index = book.categories.indexWhere((c) => c.id == categoryId);
    if (index >= 0) tabs.animateTo(index);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final book = _book;
    final tabs = _tabs;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
            child: Row(
              children: <Widget>[
                Text(
                  S.adhkarTitle,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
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
          if (book == null || tabs == null)
            const Expanded(
              child: Center(child: CircularProgressIndicator()),
            )
          else ...<Widget>[
            TabBar(
              controller: tabs,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              dividerColor: Colors.transparent,
              indicatorColor: theme.colorScheme.secondary,
              labelStyle: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              unselectedLabelStyle: theme.textTheme.titleSmall,
              tabs: <Widget>[
                for (final category in book.categories)
                  Tab(text: category.title),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: tabs,
                children: <Widget>[
                  for (final category in book.categories)
                    _CategoryList(
                      category: category,
                      repository: _repository,
                      now: _now,
                    ),
                ],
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
    final done = widget.repository.doneCount(category, category.id, widget.now);

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      itemCount: category.items.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: <Widget>[
                if (category.subtitle != null)
                  Expanded(
                    child: Text(
                      category.subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  const Spacer(),
                Text(
                  '${arabicNumber(done)} من ${arabicNumber(category.items.length)}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 64,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: category.items.isEmpty
                          ? 0
                          : done / category.items.length,
                      minHeight: 5,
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
          );
        }
        final dhikr = category.items[index - 1];
        final count = widget.repository.countFor(
          category.id,
          dhikr.id,
          widget.now,
        );
        final complete = count >= dhikr.repeat;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => DhikrReaderScreen(
                      repository: widget.repository,
                      categoryId: category.id,
                      index: index - 1,
                    ),
                  ),
                );
                if (mounted) setState(() {});
              },
              child: Padding(
                padding: const EdgeInsets.all(14),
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
                                      arabicNumber(index),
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
                        fontSize: 18,
                        height: 1.8,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
