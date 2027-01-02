import 'package:deen/features/quran/quran_navigation.dart';
import 'package:flutter_test/flutter_test.dart';

/// نطاق «الربع/الحزب» في الاستماع: الربع بيبدأ عند بداية معروفة، فآخر آية
/// فيه هي اللي قبل بداية الربع اللي بعده، ومحدودة بآخر السورة.
void main() {
  // أرقام حقيقية من assets/quran/navigation.json: الربع ١ = ١:١،
  // الربع ٢ = ٢:٢٦، الربع ٣ = ٢:٤٤.
  const List<QuranNavPoint> rubs = <QuranNavPoint>[
    QuranNavPoint(index: 1, surah: 1, ayah: 1),
    QuranNavPoint(index: 2, surah: 2, ayah: 26),
    QuranNavPoint(index: 3, surah: 2, ayah: 44),
  ];

  test('آخر آية في الربع هي اللي قبل بداية الربع اللي بعده', () {
    expect(rubEndFor(rubs, surah: 2, ayah: 26, last: 286), 43);
    expect(rubEndFor(rubs, surah: 2, ayah: 30, last: 286), 43);
  });

  test('آخر ربع في السورة بيقف عند آخر آية فيها', () {
    expect(rubEndFor(rubs, surah: 2, ayah: 44, last: 286), 286);
  });

  test('سورة ليها ربع واحد بس: النطاق للسورة كلها', () {
    expect(rubEndFor(rubs, surah: 1, ayah: 1, last: 7), 7);
  });

  test('سورة مش في القايمة: آخر السورة', () {
    expect(rubEndFor(rubs, surah: 114, ayah: 1, last: 6), 6);
  });
}
