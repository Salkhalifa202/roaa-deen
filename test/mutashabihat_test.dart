// المتشابهات من المجموعة المنشورة (CC0)، مش من مطابق محلي:
// ١٣٤٨ إدخالًا، وآية معروفة بتلاقي أخواتها، ومفيش نص قرآن في البيانات.
import 'dart:convert';
import 'dart:io';

import 'package:deen/features/quran/mutashabihat.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _B extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.view(File('${Directory.current.path}/build/unit_test_assets/$key').readAsBytesSync().buffer);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('الفهرس بيتحمّل من المجموعة المنشورة', () async {
    final Mutashabihat index = await Mutashabihat.load(bundle: _B());
    // الملف فيه ١٣٤٨ سطر، وكل زوج مكرر من الطرفين، فبعد الدمج ٦٨٥ مجموعة.
    expect(index.entryCount, 673);
    expect(index.ayahCount, greaterThan(1000));
  });

  test('آية معروفة بتلاقي مجموعتها كاملة', () async {
    final Mutashabihat index = await Mutashabihat.load(bundle: _B());
    // ٢:٢ «ذلك الكتاب لا ريب فيه» أخواتها ٨:٢ و٢٧:٢ و٣١:٣ في المجموعة.
    final List<MutashabihatEntry> entries = index.forAyah('2:2');
    expect(entries, isNotEmpty, reason: '٢:٢ لازم يكون لها متشابهات');
    final Set<String> ayahs = <String>{
      for (final MutashabihatEntry e in entries)
        for (final MutashabihatMember m in e.members) m.ayah,
    };
    expect(ayahs.contains('8:2'), isTrue);
    expect(ayahs.contains('27:2'), isTrue);
    expect(ayahs.contains('31:3'), isTrue);
    // والطرف التاني بيلاقي نفس المجموعة (الفهرس متماثل).
    expect(index.forAyah('8:2'), isNotEmpty);
  });

  test('المصدر مكتوب والقائمة بتقول إنها تجميع آلي', () async {
    expect(Mutashabihat.caveat, contains('CC0'));
    expect(Mutashabihat.caveat, contains('تجميع آلي'));
    expect(Mutashabihat.asset, endsWith('mutashabihat_waqar.json'));
  });

  test('الملف المنشور نفسه محفوظ زي ما هو', () {
    final Map<String, dynamic> raw = jsonDecode(File(
            'assets/quran/mutashabihat_waqar.json')
        .readAsStringSync()) as Map<String, dynamic>;
    expect((raw['counts'] as Map)['groups'], 1348);
    expect((raw['licence'] as String).contains('CC0'), isTrue);
  });
}
