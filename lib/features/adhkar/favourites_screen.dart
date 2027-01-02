import 'package:material_ui/material_ui.dart';

import '../../core/strings.dart';
import '../../data/adhkar_repository.dart';
import '../../data/models.dart';
import '../../theme/app_theme.dart';
import 'reader/dhikr_reader_screen.dart';
import '../../core/arabic_digits.dart';
import '../../theme/royal_ornament.dart';

/// المفضلة: كل الأذكار اللي علّمها المستخدم، من أي قسم.
class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key, required this.repository});

  final AdhkarRepository repository;

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  final DateTime _now = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: royalAppBar(context, title: S.favourites),
      body: SafeArea(
        child: FutureBuilder<AdhkarBook>(
          future: widget.repository.load(),
          builder: (context, snapshot) {
            final book = snapshot.data;
            if (book == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return AnimatedBuilder(
              animation: AdhkarRepository.favourites,
              builder: (context, _) {
                final rows = <(DhikrCategory, Dhikr)>[];
                for (final category in book.categories) {
                  for (final dhikr in category.items) {
                    if (AdhkarRepository.favourites.contains(dhikr.id)) {
                      rows.add((category, dhikr));
                    }
                  }
                }
                if (rows.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.star_border_rounded,
                            size: 40,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            S.favouritesEmpty,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              height: 1.7,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  itemCount: rows.length,
                  itemBuilder: (context, index) {
                    final (category, dhikr) = rows[index];
                    final count = widget.repository.countFor(
                      category.id,
                      dhikr.id,
                      _now,
                    );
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
                                  index: category.items.indexOf(dhikr),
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
                                    Icon(
                                      Icons.star_rounded,
                                      size: 16,
                                      color: theme.colorScheme.secondary,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      category.title,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      '${arabicNumber(count)} من ${arabicNumber(dhikr.repeat)}',
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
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
              },
            );
          },
        ),
      ),
    );
  }
}
