import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'core/brand.dart';
import 'core/notifications.dart';
import 'core/strings.dart';
import 'core/settings_controller.dart';
import 'features/home/home_shell.dart';
import 'features/prayer/adhan_controller.dart';
import 'features/prayer/adhan_screen.dart';
import 'features/prayer/prayer_service.dart';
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
  final GlobalKey<NavigatorState> _navigator = GlobalKey<NavigatorState>();
  StreamSubscription<Map<String, String>>? _adhanSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    NotificationBridge.installOpenHandler();
    _adhanSub = NotificationBridge.adhanOpened.listen(_openAdhan);
    _checkPendingAdhan();
  }

  @override
  void dispose() {
    _adhanSub?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      AdhanController.sync();
      _checkPendingAdhan();
    }
  }

  Future<void> _checkPendingAdhan() async {
    final Map<String, String>? payload =
        await NotificationBridge.takePendingAdhan();
    if (payload != null) await _openAdhan(payload);
  }

  /// نفس شاشة الأذان اللي المعاينة بتفتحها، من غير ما تبدأ الصوت تاني
  /// لأنه شغّال أصلًا من الخدمة.
  Future<void> _openAdhan(Map<String, String> payload) async {
    final NavigatorState? navigator = _navigator.currentState;
    if (navigator == null) return;
    final SettingsController settings = SettingsController.instance;
    final NextPrayer next = PrayerService.next(
      location: PrayerService.savedOrDefault(),
      methodKey: settings.methodKey,
      hanafi: settings.hanafi,
    );
    final String prayer = payload['prayer'] ?? '';
    final String label = (payload['label'] ?? '').isNotEmpty
        ? payload['label']!
        : next.slot.name;
    final String time = prayer == next.slot.key
        ? formatClock(next.slot.time)
        : formatClock(DateTime.now());
    await AdhanScreen.open(
      navigator.context,
      prayerKey: prayer,
      prayerLabel: label,
      timeLabel: time,
      playSound: false,
    );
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
          navigatorKey: _navigator,
          home: const HomeShell(),
        );
      },
    );
  }
}
