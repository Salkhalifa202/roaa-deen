import 'package:deen/core/notifications.dart';
import 'package:deen/core/settings_controller.dart';
import 'package:deen/features/prayer/prayer_checks_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// شاشة «التحقق من تذكيرات الصلاة»: كل بند بيعرض حالته الصح، والبنود
/// الأساسية بس هي اللي بتمنع رسالة «كل شيء جاهز».
void main() {
  Future<void> pump(WidgetTester tester, NotificationStatus status) async {
    // الأذان نفسه مفعّل في الحالتين، عشان الاختبار يقيس حالة النظام بس.
    SettingsController.instance.adhanEnabled = true;
    SettingsController.instance.adhanSound = true;
    await tester.pumpWidget(
      MaterialApp(home: PrayerChecksScreen(statusOverride: status)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('كل حاجة مسموحة: بيقول كل شيء جاهز', (WidgetTester tester) async {
    await pump(
      tester,
      const NotificationStatus(
        supported: true,
        notifications: true,
        exactAlarms: true,
        batteryUnrestricted: true,
        sdk: 34,
      ),
    );
    expect(find.text('كل شيء جاهز'), findsOneWidget);
  });

  testWidgets('إشعارات مقفولة: بيقول يحتاج انتباهك وفيه زرار سماح',
      (WidgetTester tester) async {
    await pump(
      tester,
      const NotificationStatus(
        supported: true,
        notifications: false,
        exactAlarms: true,
        batteryUnrestricted: true,
        sdk: 34,
      ),
    );
    expect(find.text('يحتاج انتباهك'), findsOneWidget);
    expect(find.text('سماح'), findsWidgets);
  });

  testWidgets('العدّاد بيتكتب بالأرقام العربية', (WidgetTester tester) async {
    await pump(
      tester,
      const NotificationStatus(
        supported: true,
        notifications: true,
        exactAlarms: true,
        batteryUnrestricted: true,
        sdk: 34,
      ),
    );
    expect(arabicCount(6), '٦');
    expect(arabicCount(10), '١٠');
  });
}
