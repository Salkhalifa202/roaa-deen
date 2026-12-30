import 'package:deen/core/arabic_digits.dart';
import 'package:deen/core/arabic_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('stripDiacritics', () {
    test('بيشيل الحركات ويسيب الحروف كما هي', () {
      const String withHarakat = 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ';
      expect(stripDiacritics(withHarakat), 'الحمد لله رب العالمين');
    });

    test('بيشيل الشدّة والسكون والتنوين', () {
      expect(stripDiacritics('مُحَمَّدٌ'), 'محمد');
      expect(stripDiacritics('كِتَابًا'), 'كتابا');
    });

    test('بيشيل علامات الوقف والتطويل', () {
      expect(stripDiacritics('الرَّحْمَـٰنُ ۞'), contains('الرحمن'));
      expect(stripDiacritics('الرَّحْمَـٰنُ ۞'), isNot(contains('ـ')));
    });

    test('ما بيلمسش نص من غير تشكيل', () {
      const String plain = 'إن الله مع الصابرين';
      expect(stripDiacritics(plain), plain);
    });
  });

  test('رقم الآية في نسخ النص بيتكتب بالأرقام العربية', () {
    expect('﴿${arabicNumber(255)}﴾', '﴿٢٥٥﴾');
  });
}
