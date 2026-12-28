import 'package:just_audio_background/just_audio_background.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/settings_controller.dart';
import 'core/storage.dart';
import 'core/tasbih_state.dart';
import 'features/prayer/adhan_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppStorage.init();
  SettingsController.instance.load();
  TasbihState.load();
  // تشغيل التلاوة في الخلفية: قناة الإشعار اللي بتظهر مع المشغّل.
  // لو الإعداد فشل التطبيق بيفضل شغّال، والتلاوة بتشتغل في المقدمة بس.
  try {
    await JustAudioBackground.init(
      androidNotificationChannelId: 'com.roaa.deen.channel.audio',
      androidNotificationChannelName: 'تشغيل التلاوة',
      androidNotificationOngoing: true,
    );
  } catch (_) {}

  // جدول التنبيهات بيتسلّم للجانب الأصلي قبل ما الواجهة تظهر.
  await AdhanController.sync();
  runApp(const DeenApp());
}
