import 'package:material_ui/material_ui.dart';

/// كل ما يتعلق بهوية التطبيق في مكان واحد.
///
/// لو الاسم أو الـ package id أو البراند اتغير، التعديل هنا بس:
///   - [appNameAr] و [appNameEn]: اسم التطبيق الظاهر.
///   - [packageId]: لازم يطابق applicationId في android/app/build.gradle.kts.
///   - [youtubeUrl]: رابط قناة «قصص رُؤى» — مكتوب هنا مرة واحدة بس.
///   - ألوان الهوية: الذهبي هو اللون الأساسي للأزرار والأيقونات والزخارف.
class Brand {
  const Brand._();

  static const String appNameAr = 'رُؤى';
  /// الاسم اللاتيني: النسخة القديمة كانت فيها فاصلة عليا (همزة)، وجوه سطر
  /// عربي الفاصلة دي بتاخد شكل حركة وبتتقري غلط، فبنكتبه زي الشعار: ROAA.
  static const String appNameEn = 'ROAA';

  /// رقم الإصدار كما هو في pubspec؛ بيتعرض بالأرقام العربية على الشاشة.
  static const String version = '1.0.0';
  static const String packageId = 'com.roaa.deen';
  static const String tagline = 'مسبحة وأذكار ومواقيت';

  /// قناة «قصص رُؤى الدينية» على يوتيوب.
  static const String youtubeHandle = '@RoaaTales';
  static const String youtubeUrl = 'https://www.youtube.com/@RoaaTales';
  static const String storiesTitle = 'قصص رُؤى الدينية';
  static const String storiesSubtitle = 'أحدث القصص على قناتنا على يوتيوب';

  /// بريد التواصل والدعم اللي بيتعرض في «عن التطبيق». مكتوب هنا مرة واحدة
  /// بس، ولازم يطابق العنوان اللي في docs/privacy-policy.md.
  static const String supportEmail = 'elsayedahmeduuuu@gmail.com';

  /// علامة ROAA: الذهبي على أسود، شفافة الخلفية.
  static const String markAsset = 'assets/branding/roaa_mark.png';

  // ---- ألوان الهوية ----
  /// الذهبي الأساسي (الأزرار والأيقونات والزخارف).
  static const Color gold = Color(0xFFC9A227);

  /// ذهبي غامق للنصوص على الخلفية الفاتحة (تباين أعلى).
  static const Color goldDeep = Color(0xFF8A6A16);

  /// ذهبي مضيء للوضع الداكن.
  static const Color goldBright = Color(0xFFE0C158);

  /// أسود العلامة، خلفية الوضع الداكن.
  static const Color ink = Color(0xFF0B0B0C);
  static const Color inkSurface = Color(0xFF151517);

  /// خلفية الوضع النهاري الهادئ.
  static const Color cream = Color(0xFFFAF7F1);
  static const Color creamSurface = Color(0xFFFFFFFF);
  static const Color hairlineLight = Color(0xFFE8E1D2);
  static const Color hairlineDark = Color(0xFF26262B);
}
