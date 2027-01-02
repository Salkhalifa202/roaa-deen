// فهرس السور من داخل القراءة.
//
// الشريط السفلي بيفتح الفهرس ده بدل ما يرجّع القارئ للتاب: القارئ بيسيب
// صفحته ويروح لسورة تانية ويرجع. بيرجّع رقم السورة في `Navigator.pop`،
// والقارئ هو اللي يفتحها — الشاشة دي مش بتعرف حاجة عن المصحف نفسه.
import 'package:material_ui/material_ui.dart';

import '../../core/arabic_digits.dart';
import 'quran_repository.dart';
import 'surah_index.dart';

class SurahIndexScreen extends StatelessWidget {
  const SurahIndexScreen({super.key, required this.repository, this.current});

  final QuranRepository repository;

  /// السورة اللي القارئ واقف عليها، بتتعلم عشان يعرف مكانه.
  final int? current;

  @override
  Widget build(BuildContext context) {
    const Color kGreen = Color(0xFF14442F);
    return Scaffold(
      backgroundColor: const Color(0xFFFBF7E6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFBF7E6),
        elevation: 0,
        foregroundColor: kGreen,
        title: const Text(
          'فهرس السور',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: kGreen,
          ),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 20),
        itemCount: 114,
        separatorBuilder: (BuildContext _, int _) => const Divider(height: 1, color: Color(0xFFE6DCC2)),
        itemBuilder: (BuildContext context, int i) {
          final int number = i + 1;
          final SurahMeta? meta = repository.surah(number)?.meta;
          final int page = surahStartPages[number] ?? 1;
          final bool here = number == current;
          return ListTile(
            onTap: () => Navigator.of(context).pop(number),
            leading: CircleAvatar(
              radius: 15,
              backgroundColor: here ? kGreen : const Color(0xFFE9E0C8),
              child: Text(
                arabicNumber(number),
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  color: here ? const Color(0xFFFBF7E6) : kGreen,
                ),
              ),
            ),
            title: Text(
              meta?.name ?? 'سورة ${arabicNumber(number)}',
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 14,
                color: Color(0xFF2A2118),
              ),
            ),
            subtitle: Text(
              'صفحة ${arabicNumber(page)}',
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11,
                color: Color(0xFF7A6E5A),
              ),
            ),
            trailing: here
                ? const Icon(Icons.bookmark_rounded, size: 16, color: kGreen)
                : null,
          );
        },
      ),
    );
  }
}
