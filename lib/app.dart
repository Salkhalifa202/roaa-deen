import 'package:material_ui/material_ui.dart';

import 'core/brand.dart';
import 'core/settings_controller.dart';
import 'features/home/home_shell.dart';
import 'features/prayer/adhan_controller.dart';
import 'theme/app_theme.dart';

/// التطبيق: عربي بالكامل، اتجاه RTL، وضع فاتح وداكن.
///
/// بيراقب دورة حياة التطبيق: كل مرة يرجع للمقدمة بيعيد مزامنة جدول
/// التنبيهات وإشعار العدّاد (المواقيت بتتغيّر مع اليوم والموقع).
class DeenApp extends StatefulWidget {
  const DeenApp({super.key});

  @override
  State<DeenApp> createState() => _DeenAppState();
}

class _DeenAppState extends State<DeenApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      AdhanController.sync();
    }
  }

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
