import 'package:deen/features/prayer/last_third.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('lastThirdStart', () {
    test('ليل ١١ ساعة من ٦م لـ٥ص: الثلث الأخير يبدأ ١:٢٠', () {
      final DateTime maghrib = DateTime(2026, 12, 30, 18);
      final DateTime fajr = DateTime(2026, 12, 31, 5);
      final DateTime third = lastThirdStart(maghrib: maghrib, fajr: fajr);
      expect(third, DateTime(2026, 12, 31, 1, 20));
    });

    test('ليل ١٢ ساعة: الثلث الأخير ٤ ساعات قبل الفجر', () {
      final DateTime maghrib = DateTime(2026, 6, 1, 19);
      final DateTime fajr = DateTime(2026, 6, 2, 4);
      final DateTime third = lastThirdStart(maghrib: maghrib, fajr: fajr);
      expect(third, DateTime(2026, 6, 2, 1));
    });

    test('لو الفجر قبل المغرب (بيانات غلط) بيرجع الفجر نفسه', () {
      final DateTime maghrib = DateTime(2026, 12, 30, 18);
      final DateTime fajr = DateTime(2026, 12, 30, 5);
      expect(lastThirdStart(maghrib: maghrib, fajr: fajr), fajr);
    });
  });
}
