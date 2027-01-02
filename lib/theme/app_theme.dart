import 'package:material_ui/material_ui.dart';

import '../core/brand.dart';

/// مقياس واحد للخطوط: ٧ درجات بس، وأي مقاس برّه الجدول يتقرّب لأقرب درجة.
/// الرقم اللي مش في الجدول هو اللي بيعمل «مشاكل في الخطوط» — ٢٩ مقاس مختلف
/// كانوا في الشجرة قبل المقياس ده.
class AppTypography {
  const AppTypography._();

  /// رقم العدّاد الكبير والعنوان الرئيسي.
  static const double display = 40;

  /// عنوان شاشة أو قسم.
  static const double title = 22;

  /// عنوان كارت.
  static const double subtitle = 18;

  /// نص عادي.
  static const double body = 15;

  /// نص ثانوي.
  static const double bodySmall = 13.5;

  /// أزرار ولافتات.
  static const double label = 12.5;

  /// شرح صغير ومصدر.
  static const double caption = 11;

  /// المسافات بين السطور: واسعة للنصوص العربية الطويلة، عادية للواجهة.
  static const double longTextHeight = 1.8;
  static const double uiHeight = 1.4;
}

/// المظهر: الذهبي أساسي، وضع نهاري هادئ ووضع داكن مريح للقراءة.
/// خط Cairo للواجهة، وAmiri لنصوص الأذكار.
class AppTheme {
  const AppTheme._();

  static const String uiFont = 'Cairo';
  static const String textFont = 'Amiri';

  /// خط العناوين: Cairo Bold. اختاره سيد من ورقة مقارنة بين ReemKufi
  /// وAmiri وCairo، لأن ReemKufi كانت تلزق حاء «الحسنى» في سينها،
  /// وCairo هي الخط اللي شايل باقي الواجهة فمافيش خط تالت في الشاشة.
  static const String titleFont = 'Cairo';

  /// خط النصوص الدينية الطويلة: أذكار، أدعية، تفسير، دعاء الختم.
  /// اتقاس على لقطة المرجع: Scheherazade New أقرب من Amiri Regular
  /// (سُمك/ارتفاع 0.086 مقابل 0.098، والمرجع 0.069) وأقرب بكتير من Amiri Bold.
  ///
  /// لسه مش مفعّل، والسبب اتغيّر بعد الفحص: Scheherazade **عنده** كل
  /// الحروف المطلوبة (ﷺ U+FDFA و۝ U+06DD والوقف)، والدليل من الـcmap.
  /// اللي بيحصل إن النقطتين «:» بتترسم مربع أسود في شاشة الأذكار — عيب في
  /// الرسم نفسه مش حرف ناقص. لحد ما يتحل، Amiri هو المستخدم.
  static const String scheherazade = 'Scheherazade';
  static const String longTextFont = textFont;

  /// خط نصوص الأذكار. بيتغيّر في الاختبار لمقارنة الخطوط.
  static String adhkarFont = longTextFont;

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    // الذهبي أساسي في الوضعين، مع نسخة أغمق في النهاري لضمان التباين.
    final gold = isDark ? Brand.goldBright : Brand.goldDeep;

    final scheme = ColorScheme.fromSeed(
      seedColor: Brand.gold,
      brightness: brightness,
    ).copyWith(
      primary: gold,
      onPrimary: isDark ? const Color(0xFF1A1500) : Colors.white,
      // في النهاري الذهبي الفاتح (#C9A227) تباينه ٢٫٥:١ على الكريمي، والنص
      // الصغير محتاج ٤٫٥:١. فالدرجة الأعمق (#8A6A16) هي اللي بتستخدم في
      // النص والأيقونة على الورق الفاتح، زي primary بالظبط.
      secondary: gold,
      onSecondary: isDark ? const Color(0xFF1A1500) : Colors.white,
      surface: isDark ? Brand.inkSurface : Brand.creamSurface,
      onSurface: isDark ? const Color(0xFFF2EFE7) : const Color(0xFF1B1A17),
      onSurfaceVariant:
          isDark ? const Color(0xFFA9A49A) : const Color(0xFF6B665C),
      surfaceContainerHighest:
          isDark ? const Color(0xFF1E1E22) : const Color(0xFFF0EBDF),
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: uiFont,
      // Cairo مفيهوش رسم «ﷺ»؛ Amiri خط احتياطي بيمنع المربع الفاضي في أي
      // نص مش متغطي بـ[MarkedText].
      fontFamilyFallback: const <String>[textFont],
    );

    final textTheme = base.textTheme
        .apply(
          fontFamily: uiFont,
          fontFamilyFallback: const <String>[textFont],
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
        )
        .copyWith(
          displayLarge: base.textTheme.displayLarge?.copyWith(
            fontFamily: textFont,
            color: scheme.onSurface,
          ),
          displayMedium: base.textTheme.displayMedium?.copyWith(
            fontFamily: textFont,
            color: scheme.onSurface,
          ),
        );

    // العناوين بخط Cairo Bold، والنصوص الطويلة بخط Amiri.
    // المقاسات كلها من [AppTypography] — ممنوع رقم محلي جديد.
    final TextTheme scaled = textTheme.copyWith(
      displayLarge: textTheme.displayLarge?.copyWith(
        fontFamily: textFont,
        fontSize: AppTypography.display,
        fontWeight: FontWeight.w700,
        height: 1.25,
      ),
      displayMedium: textTheme.displayMedium?.copyWith(
        fontFamily: textFont,
        fontSize: AppTypography.display,
        fontWeight: FontWeight.w700,
        height: 1.25,
      ),
      headlineSmall: textTheme.headlineSmall?.copyWith(
        fontFamily: titleFont,
        fontSize: AppTypography.title,
        fontWeight: FontWeight.w700,
        height: AppTypography.uiHeight,
      ),
      titleLarge: textTheme.titleLarge?.copyWith(
        fontFamily: titleFont,
        fontSize: AppTypography.title,
        fontWeight: FontWeight.w700,
        height: AppTypography.uiHeight,
      ),
      titleMedium: textTheme.titleMedium?.copyWith(
        fontFamily: titleFont,
        fontSize: AppTypography.subtitle,
        fontWeight: FontWeight.w700,
        height: AppTypography.uiHeight,
      ),
      titleSmall: textTheme.titleSmall?.copyWith(
        fontFamily: titleFont,
        fontSize: AppTypography.body,
        fontWeight: FontWeight.w600,
        height: AppTypography.uiHeight,
      ),
      bodyLarge: textTheme.bodyLarge?.copyWith(
        fontSize: AppTypography.body,
        fontWeight: FontWeight.w500,
        height: AppTypography.uiHeight,
      ),
      bodyMedium: textTheme.bodyMedium?.copyWith(
        fontSize: AppTypography.body,
        fontWeight: FontWeight.w500,
        height: AppTypography.uiHeight,
      ),
      bodySmall: textTheme.bodySmall?.copyWith(
        fontSize: AppTypography.bodySmall,
        fontWeight: FontWeight.w500,
        height: AppTypography.uiHeight,
      ),
      labelLarge: textTheme.labelLarge?.copyWith(
        fontSize: AppTypography.label,
        fontWeight: FontWeight.w600,
        height: AppTypography.uiHeight,
      ),
      labelMedium: textTheme.labelMedium?.copyWith(
        fontSize: AppTypography.label,
        fontWeight: FontWeight.w600,
        height: AppTypography.uiHeight,
      ),
      labelSmall: textTheme.labelSmall?.copyWith(
        fontSize: AppTypography.caption,
        fontWeight: FontWeight.w500,
        height: AppTypography.uiHeight,
      ),
    );

    final TextTheme titled = scaled.copyWith(
      headlineSmall: scaled.headlineSmall,
      titleLarge: scaled.titleLarge,
    );

    return base.copyWith(
      scaffoldBackgroundColor: isDark ? Brand.ink : Brand.cream,
      textTheme: titled,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        centerTitle: true,
        elevation: 0,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      // الأيقونات كلها ذهبية افتراضياً؛ أي أيقونة بلون صريح بتفضل زي ما هي.
      iconTheme: IconThemeData(color: gold),
      listTileTheme: ListTileThemeData(
        iconColor: gold,
        textColor: scheme.onSurface,
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          // إطار ذهبي خفيف: خط رفيع مش زخرفة.
          side: BorderSide(
            color: Brand.gold.withValues(alpha: isDark ? 0.34 : 0.26),
            width: 0.9,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? Brand.inkSurface : Brand.creamSurface,
        surfaceTintColor: Colors.transparent,
        // التبويب النشط أخضر غامق (نفس زمردي الخرطوشة) على مؤشّر خفيف.
        indicatorColor: isDark
            ? const Color(0xFF17514E)
            : const Color(0xFF0E3B3A).withValues(alpha: 0.10),
        iconTheme: WidgetStateProperty.resolveWith((Set<WidgetState> states) {
          final bool selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? (isDark ? Brand.goldBright : const Color(0xFF0E3B3A))
                : scheme.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStatePropertyAll(
          textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        elevation: 0,
      ),
      dividerTheme: DividerThemeData(
        color: isDark ? Brand.hairlineDark : Brand.hairlineLight,
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: gold,
          side: BorderSide(color: gold.withValues(alpha: 0.5)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: gold),
      ),
      chipTheme: base.chipTheme.copyWith(
        selectedColor: scheme.secondary,
        backgroundColor: scheme.surface,
        side: BorderSide(color: isDark ? Brand.hairlineDark : Brand.hairlineLight),
        labelStyle: textTheme.labelMedium,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}
