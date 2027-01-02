import 'package:deen/core/settings_controller.dart';
import 'package:deen/core/storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// التشغيل المتتابع: مفعّل من أول تشغيل، وبيقفل من الإعدادات ويُحفظ.
///
/// القرار (٢ يناير ٢٠٢٧): الضغط على «استماع» عند آية يبدأ منها ويكمّل لوحده
/// لآخر السورة، مش اختياري كل مرة.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
  });

  test('مفعّل افتراضيًا على جهاز جديد', () {
    SettingsController.instance.load();
    expect(SettingsController.instance.sequentialPlayback, isTrue);
  });

  test('القفل بيتحفظ ويفضل مقفول بعد إعادة التحميل', () async {
    final SettingsController settings = SettingsController.instance;
    await settings.setSequentialPlayback(false);
    expect(settings.sequentialPlayback, isFalse);

    settings.load();
    expect(settings.sequentialPlayback, isFalse);
  });

  test('الفتح بيتحفظ كمان', () async {
    final SettingsController settings = SettingsController.instance;
    await settings.setSequentialPlayback(false);
    await settings.setSequentialPlayback(true);

    settings.load();
    expect(settings.sequentialPlayback, isTrue);
  });
}
