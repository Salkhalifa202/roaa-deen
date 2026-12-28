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
  // جدول التنبيهات بيتسلّم للجانب الأصلي قبل ما الواجهة تظهر.
  await AdhanController.sync();
  runApp(const DeenApp());
}
