import 'package:material_ui/material_ui.dart';

import 'core/brand.dart';
import 'core/settings_controller.dart';
import 'features/home/home_shell.dart';
import 'theme/app_theme.dart';

/// التطبيق: عربي بالكامل، اتجاه RTL، وضع فاتح وداكن.
class DeenApp extends StatelessWidget {
  const DeenApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = SettingsController.instance;
    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) {
        return MaterialApp(
          title: Brand.appNameAr,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: settings.themeMode,
          locale: const Locale('ar'),
          supportedLocales: const <Locale>[Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) => Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          ),
          home: const HomeShell(),
        );
      },
    );
  }
}
