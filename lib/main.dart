import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/settings_controller.dart';
import 'core/storage.dart';
import 'core/tasbih_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppStorage.init();
  SettingsController.instance.load();
  TasbihState.load();
  runApp(const DeenApp());
}
