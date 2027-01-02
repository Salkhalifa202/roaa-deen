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

  /// تنبيه الأذان: مفتاح عام، واختيار لكل صلاة، وصوت من عدمه.
  bool adhanEnabled = false;

  /// تلوين أحكام التجويد في صفحة المصحف: بيبدّل بين نسخة المطبوع الملوّنة
  /// ونسخة الحروف السودا، الاتنين بنفس المقاس ومكان كل سطر.
  bool tajweedColours = true;
  Set<String> adhanPrayers = <String>{...prayerKeys};
  bool adhanSound = true;

  /// مفتاح التسجيل المختار من [adhanSounds]، أو 'device' لنغمة الجهاز.
  /// الافتراضي: أذان حقيقي مضمّن (قسّاس)، مش نغمة الجهاز.
  String adhanSoundId = 'qassas';

  /// صوت مختار لكل صلاة على حدة. اللي مش موجود هنا بياخد [adhanSoundId].
  Map<String, String> adhanSoundByPrayer = <String, String>{};

  /// تنبيه مبكر قبل الأذان: مفتاح، وعدد الدقايق (5 أو 10 أو 15).
  bool adhanEarlyEnabled = false;
  int adhanEarlyMinutes = 10;

  /// ملف صوت اختاره المستخدم من جهازه (URI مصرّح بيه) واسمه للعرض.
  bool adhanVibrate = true;
  String adhanBackgroundId = 'star';

  String? adhanLocalUri;
  String? adhanLocalLabel;

  /// التشغيل المتتابع للتلاوة: مفعّل افتراضيًا (قرار صاحب التطبيق، ٢ يناير
  /// ٢٠٢٧). لما يبقى مقفول، الضغط على «استماع» بيسأل عن النطاق زي الأول.
  bool sequentialPlayback = true;

  /// عدّاد الصلاة القادمة في شريط الإشعارات.
  bool countdownEnabled = false;

  /// منبّه الثلث الأخير من الليل.
  bool qiyamAlarmEnabled = false;

  /// دقائق التعديل لكل صلاة (سالب أو موجب) لمطابقة المسجد.
  final Map<String, int> prayerOffsets = <String, int>{};

  /// مفاتيح الصلوات الخمس بالترتيب.
  static const List<String> prayerKeys = <String>[
    'fajr',
    'dhuhr',
    'asr',
    'maghrib',
    'isha',
  ];

  /// أقصى تعديل بالدقائق في الاتجاهين.
  static const int maxOffset = 30;

  int offsetFor(String prayer) => prayerOffsets[prayer] ?? 0;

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

    adhanEnabled = AppStorage.getBool(K.adhanEnabled);
    tajweedColours = AppStorage.getBool(K.tajweedColours, true);
    adhanSound = AppStorage.getBool(K.adhanSound, true);
    adhanSoundId = AppStorage.getString(K.adhanSoundId) ?? 'qassas';
    adhanVibrate = AppStorage.getBool(K.adhanVibrate, true);
    adhanBackgroundId = AppStorage.getString(K.adhanBackground) ?? 'star';
    adhanEarlyEnabled = AppStorage.getBool(K.adhanEarlyEnabled);
    adhanEarlyMinutes = AppStorage.getInt(K.adhanEarlyMinutes, 10);
    adhanLocalUri = AppStorage.getString(K.adhanLocalUri);
    adhanLocalLabel = AppStorage.getString(K.adhanLocalLabel);
    adhanSoundByPrayer = <String, String>{};
    final String? savedSounds = AppStorage.getString(K.adhanSoundByPrayer);
    if (savedSounds != null && savedSounds.isNotEmpty) {
      for (final String pair in savedSounds.split(';')) {
        final int at = pair.indexOf('=');
        if (at <= 0) continue;
        adhanSoundByPrayer[pair.substring(0, at)] = pair.substring(at + 1);
      }
    }
    sequentialPlayback = AppStorage.getBool(K.quranSequential, true);
    countdownEnabled = AppStorage.getBool(K.countdownEnabled);
    qiyamAlarmEnabled = AppStorage.getBool(K.qiyamAlarmEnabled);
    // الحالة بتبدأ من الافتراضي كل مرة: «كل الصلوات» لو مفيش حاجة محفوظة،
    // ونص فاضي معناه إن المستخدم قفلهم كلهم.
    final String? savedPrayers = AppStorage.getString(K.adhanPrayers);
    adhanPrayers = savedPrayers == null
        ? <String>{...prayerKeys}
        : savedPrayers
            .split(',')
            .where((String key) => prayerKeys.contains(key))
            .toSet();
    prayerOffsets.clear();
    for (final String key in prayerKeys) {
      final int minutes = AppStorage.getInt(K.offset(key));
      if (minutes != 0) prayerOffsets[key] = minutes;
    }
  }

  Future<void> setTajweedColours(bool value) async {
    tajweedColours = value;
    await AppStorage.setBool(K.tajweedColours, value);
    notifyListeners();
  }

  Future<void> setAdhanEnabled(bool value) async {
    adhanEnabled = value;
    await AppStorage.setBool(K.adhanEnabled, value);
    notifyListeners();
  }

  Future<void> setAdhanPrayer(String prayer, bool value) async {
    if (value) {
      adhanPrayers.add(prayer);
    } else {
      adhanPrayers.remove(prayer);
    }
    await AppStorage.setString(
      K.adhanPrayers,
      (adhanPrayers.toList()..sort()).join(','),
    );
    notifyListeners();
  }

  Future<void> setAdhanSound(bool value) async {
    adhanSound = value;
    await AppStorage.setBool(K.adhanSound, value);
    notifyListeners();
  }

  /// الصوت الفعلي لصلاة معيّنة: اختيارها الخاص، وإلا الافتراضي.
  String adhanSoundIdFor(String prayer) =>
      adhanSoundByPrayer[prayer] ?? adhanSoundId;

  Future<void> setAdhanSoundId(String id) async {
    adhanSoundId = id;
    await AppStorage.setString(K.adhanSoundId, id);
    notifyListeners();
  }

  Future<void> setAdhanVibrate(bool value) async {
    adhanVibrate = value;
    await AppStorage.setBool(K.adhanVibrate, value);
    notifyListeners();
  }

  Future<void> setAdhanBackground(String id) async {
    adhanBackgroundId = id;
    await AppStorage.setString(K.adhanBackground, id);
    notifyListeners();
  }

  Future<void> setAdhanEarlyEnabled(bool value) async {
    adhanEarlyEnabled = value;
    await AppStorage.setBool(K.adhanEarlyEnabled, value);
    notifyListeners();
  }

  Future<void> setAdhanEarlyMinutes(int value) async {
    adhanEarlyMinutes = value;
    await AppStorage.setInt(K.adhanEarlyMinutes, value);
    notifyListeners();
  }

  Future<void> setQiyamAlarmEnabled(bool value) async {
    qiyamAlarmEnabled = value;
    await AppStorage.setBool(K.qiyamAlarmEnabled, value);
    notifyListeners();
  }

  Future<void> setAdhanLocal(String uri, String label) async {
    adhanLocalUri = uri;
    adhanLocalLabel = label;
    await AppStorage.setString(K.adhanLocalUri, uri);
    await AppStorage.setString(K.adhanLocalLabel, label);
    notifyListeners();
  }

  Future<void> clearAdhanLocal() async {
    adhanLocalUri = null;
    adhanLocalLabel = null;
    await AppStorage.remove(K.adhanLocalUri);
    await AppStorage.remove(K.adhanLocalLabel);
    notifyListeners();
  }

  Future<void> setAdhanSoundFor(String prayer, String id) async {
    adhanSoundByPrayer = <String, String>{...adhanSoundByPrayer, prayer: id};
    await AppStorage.setString(
      K.adhanSoundByPrayer,
      adhanSoundByPrayer.entries
          .map((MapEntry<String, String> e) => '${e.key}=${e.value}')
          .join(';'),
    );
    notifyListeners();
  }

  Future<void> setSequentialPlayback(bool value) async {
    sequentialPlayback = value;
    await AppStorage.setBool(K.quranSequential, value);
    notifyListeners();
  }

  Future<void> setCountdownEnabled(bool value) async {
    countdownEnabled = value;
    await AppStorage.setBool(K.countdownEnabled, value);
    notifyListeners();
  }

  Future<void> setOffset(String prayer, int minutes) async {
    final int clamped = minutes.clamp(-maxOffset, maxOffset);
    if (clamped == 0) {
      prayerOffsets.remove(prayer);
    } else {
      prayerOffsets[prayer] = clamped;
    }
    await AppStorage.setInt(K.offset(prayer), clamped);
    notifyListeners();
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
