import 'package:material_ui/material_ui.dart';

import '../../core/strings.dart';
import '../../theme/app_theme.dart';
import '../../data/adhkar_repository.dart';
import '../../data/models.dart';
import 'dhikr_detail_screen.dart';

/// قائمة الأذكار: تبويب لكل تصنيف (صباح / مساء) وعدّاد لكل ذكر.
class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key, this.initialCategoryId, this.repository});

  /// يفتح تبويبًا معيّنًا مباشرة (morning / evening / sleep).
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
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Text(
              S.adhkarTitle,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (book != null && book.isSample)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: theme.colorScheme.secondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        book.note ?? S.adhkarSampleNotice,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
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
                for (final category in book.categories) Tab(text: category.title),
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
                  '$done من ${category.items.length}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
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
                    builder: (_) => DhikrDetailScreen(
                      repository: widget.repository,
                      category: category,
                      initialIndex: index - 1,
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
                                ? theme.colorScheme.secondary.withValues(alpha: 0.2)
                                : theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: complete
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 15,
                                  color: theme.colorScheme.secondary,
                                )
                              : Text(
                                  '$index',
                                  style: theme.textTheme.labelSmall,
                                ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '×${dhikr.repeat}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '$count من ${dhikr.repeat}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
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
