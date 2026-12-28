import 'package:adhan/adhan.dart';

/// طرق حساب المواقيت المتاحة في الإعدادات.
/// الافتراضي: الهيئة المصرية العامة للمساحة.
class PrayerMethod {
  const PrayerMethod(this.key, this.label, this.method);

  final String key;
  final String label;
  final CalculationMethod method;
}

const List<PrayerMethod> prayerMethods = <PrayerMethod>[
  PrayerMethod('egyptian', 'الهيئة المصرية العامة للمساحة', CalculationMethod.egyptian),
  PrayerMethod('mwl', 'رابطة العالم الإسلامي', CalculationMethod.muslim_world_league),
  PrayerMethod('umm_al_qura', 'أم القرى – مكة المكرمة', CalculationMethod.umm_al_qura),
  PrayerMethod('karachi', 'جامعة العلوم الإسلامية – كراتشي', CalculationMethod.karachi),
  PrayerMethod('north_america', 'ISNA – أمريكا الشمالية', CalculationMethod.north_america),
  PrayerMethod('dubai', 'دبي', CalculationMethod.dubai),
  PrayerMethod('kuwait', 'الكويت', CalculationMethod.kuwait),
  PrayerMethod('qatar', 'قطر', CalculationMethod.qatar),
  PrayerMethod('singapore', 'سنغافورة', CalculationMethod.singapore),
  PrayerMethod('turkey', 'تركيا', CalculationMethod.turkey),
  PrayerMethod('tehran', 'طهران', CalculationMethod.tehran),
  PrayerMethod('moonsighting', 'لجنة رؤية الهلال', CalculationMethod.moon_sighting_committee),
];

PrayerMethod prayerMethodByKey(String key) => prayerMethods.firstWhere(
      (m) => m.key == key,
      orElse: () => prayerMethods.first,
    );
