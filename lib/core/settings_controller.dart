import 'package:material_ui/material_ui.dart';

import 'storage.dart';

/// إعدادات المستخدم: المظهر، طريقة الحساب، مذهب العصر، والموقع المحفوظ.
class SettingsController extends ChangeNotifier {
  SettingsController._();

  static final SettingsController instance = SettingsController._();

  ThemeMode themeMode = ThemeMode.system;
  String methodKey = 'egyptian';
  bool hanafi = false;

  double? latitude;
  double? longitude;
  String? locationLabel;
  bool locationIsFallback = true;

  bool get hasLocation => latitude != null && longitude != null;

  void load() {
    final mode = AppStorage.getString(K.themeMode);
    themeMode = switch (mode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    methodKey = AppStorage.getString(K.methodKey) ?? 'egyptian';
    hanafi = AppStorage.getBool(K.hanafi);
    latitude = AppStorage.getDouble(K.locLat);
    longitude = AppStorage.getDouble(K.locLng);
    locationLabel = AppStorage.getString(K.locLabel);
    locationIsFallback = AppStorage.getBool(K.locFallback, true);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    await AppStorage.setString(K.themeMode, switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    });
    notifyListeners();
  }

  Future<void> setMethodKey(String key) async {
    methodKey = key;
    await AppStorage.setString(K.methodKey, key);
    notifyListeners();
  }

  Future<void> setHanafi(bool value) async {
    hanafi = value;
    await AppStorage.setBool(K.hanafi, value);
    notifyListeners();
  }

  Future<void> saveLocation({
    required double lat,
    required double lng,
    required String label,
    required bool isFallback,
  }) async {
    latitude = lat;
    longitude = lng;
    locationLabel = label;
    locationIsFallback = isFallback;
    await AppStorage.setDouble(K.locLat, lat);
    await AppStorage.setDouble(K.locLng, lng);
    await AppStorage.setString(K.locLabel, label);
    await AppStorage.setBool(K.locFallback, isFallback);
    notifyListeners();
  }
}
