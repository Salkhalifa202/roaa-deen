/// نصوص شاشات المسبحة — فصحى، وكل رقم بيتعرض بيمر من `arabicNumber`.
///
/// النصوص هنا مش في `core/strings.dart` عشان شاشات المسبحة تفضل في مجلدها
/// لوحدها، وأي تعديل فيها ما يلمسش نصوص باقي الشاشات.
library;

import '../../core/arabic_digits.dart';
class TasbihTexts {
  const TasbihTexts._();

  static const String title = 'المسبحة';
  static const String hint = 'اضغط للتسبيح';
  static const String ofTarget = 'من';
  static const String target = 'الهدف';
  static const String reset = 'تصفير';
  static const String resetDone = 'أُعيد العدّاد إلى الصفر';
  static const String sound = 'الصوت';
  static const String haptic = 'الاهتزاز';
  static const String on = 'مفعّل';
  static const String off = 'متوقف';

  static const String material = 'الخامة';
  static const String materialHint =
      'الخامة بتغيّر ألوان الحبات والخلفية مع بعض، والعدّ زي ما هو.';

  static const String library = 'مكتبة الأذكار';
  static const String librarySubtitle =
      'أذكار المسبحة المأثورة، بفضل كل ذكر ومرجعه';
  static const String virtue = 'الفضل';
  static const String source = 'المصدر';
  static const String recommended = 'العدد المستحب';
  static const String useDhikr = 'التسبيح بهذا الذكر';
  static const String repeatUnit = 'مرة';
  static const String dhikrTitle = 'الذكر وفضله';
  static const String countNote =
      'كل نص هنا محقَّق كلمة بكلمة على مصدره الأصلي (صحيح البخاري وصحيح مسلم وسنن الترمذي) برقم الحديث، مش منقولًا عن كتاب وسيط. والعدد المستحب مأخوذ من نص الحديث حين حدّد عددًا، وإلا فمن هدي التسبيح المعروف.';

  static const String stats = 'الإحصائيات';
  static const String statsTitle = 'إحصائيات المسبحة';
  static const String today = 'اليوم';
  static const String total = 'الإجمالي';
  static const String streak = 'السلسلة';
  static const String bestStreak = 'أفضل سلسلة';
  static const String dayUnit = 'يوم';
  static const String daysUnit = 'أيام';
  static const String lastSeven = 'آخر سبعة أيام';
  static const String noStreak = 'لا سلسلة بعد — سبّح اليوم لتبدأ';
  static const String streakNote =
      'السلسلة هي عدد الأيام المتتابعة التي سبّحت فيها. تنقطع السلسلة إذا مرّ يوم كامل دون تسبيح.';
  static const String targetReached = 'أتممت الهدف';
  static const String todayGoal = 'هدف اليوم';
  static const String bestDay = 'أعلى يوم';

  static const String calendarTitle = 'التقويم الشهري';
  static const String calendarLink = 'التقويم الشهري';
  static const String previousMonth = 'الشهر السابق';
  static const String nextMonth = 'الشهر التالي';
  static const String monthTotal = 'إجمالي الشهر';
  static const String monthActiveDays = 'أيام فيها تسبيح';
  static const String monthPeak = 'أعلى يوم';
  static const String less = 'أقل';
  static const String more = 'أكثر';

  /// أسماء الشهور الميلادية بالعربية.
  static const List<String> months = <String>[
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static String monthName(int month) => months[(month - 1).clamp(0, 11)];

  /// رؤوس أعمدة التقويم — الأسبوع يبدأ بالسبت.
  static const List<String> calendarWeekdays = <String>[
    'السبت',
    'الأحد',
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
  ];
  static const String activeDays = 'أيام فيها تسبيح';

  /// صيغة العدد مع كلمة «يوم» بالعربية الصحيحة.
  static String dayCount(int n) {
    if (n == 1) return 'يوم واحد';
    if (n == 2) return 'يومان';
    if (n >= 3 && n <= 10) return '${arabicNumber(n)} أيام';
    return '${arabicNumber(n)} يومًا';
  }

  /// أسماء أيام الأسبوع بالترتيب اللي بيرجّعه `DateTime.weekday` (١ = الاثنين).
  static const List<String> weekdays = <String>[
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  /// اختصار لأسماء الأيام تحت أعمدة الرسم.
  static const List<String> weekdaysShort = <String>[
    'ن',
    'ث',
    'ر',
    'خ',
    'ج',
    'س',
    'ح',
  ];
}
