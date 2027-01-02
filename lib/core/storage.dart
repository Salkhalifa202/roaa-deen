import 'package:shared_preferences/shared_preferences.dart';

/// تخزين محلي بسيط فوق SharedPreferences.
class AppStorage {
  const AppStorage._();

  static SharedPreferences? _instance;

  /// يقدر يتنادى أكتر من مرة (كل اختبار بيبدأ بتخزين فاضي).
  static Future<void> init() async {
    _instance = await SharedPreferences.getInstance();
  }

  static SharedPreferences get _prefs => _instance!;

  static SharedPreferences get prefs => _prefs;

  static int getInt(String key, [int fallback = 0]) =>
      _prefs.getInt(key) ?? fallback;

  static Future<void> setInt(String key, int value) => _prefs.setInt(key, value);

  static String? getString(String key) => _prefs.getString(key);

  static Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  static double? getDouble(String key) => _prefs.getDouble(key);

  static Future<void> setDouble(String key, double value) =>
      _prefs.setDouble(key, value);

  static bool getBool(String key, [bool fallback = false]) =>
      _prefs.getBool(key) ?? fallback;

  static Future<void> setBool(String key, bool value) =>
      _prefs.setBool(key, value);

  static Future<void> remove(String key) => _prefs.remove(key);

  /// كل المفاتيح المحفوظة — بيستخدمها سجل العبادات لقراءة تاريخه كله.
  static Set<String> keys() => _prefs.getKeys();
}

/// مفاتيح التخزين في مكان واحد.
class K {
  const K._();

  static const tasbihCount = 'tasbih.count';
  static const tasbihTarget = 'tasbih.target';
  static const tasbihPhrase = 'tasbih.phrase';

  static const themeMode = 'settings.themeMode';
  static const methodKey = 'settings.methodKey';
  static const hanafi = 'settings.hanafi';

  static const locLat = 'location.lat';
  static const locLng = 'location.lng';
  static const locLabel = 'location.label';
  static const locFallback = 'location.isFallback';

  static const favourites = 'adhkar.favourites';

  static const khatmaStart = 'khatma.start';
  static const khatmaDays = 'khatma.days';
  static const khatmaRead = 'khatma.read';

  static const adhanEnabled = 'adhan.enabled';

  /// تلوين أحكام التجويد في صفحة المصحف.
  static const tajweedColours = 'mushaf.tajweed';
  static const adhanPrayers = 'adhan.prayers';
  static const adhanSound = 'adhan.sound';
  static const adhanSoundId = 'adhan.soundId';
  static const adhanSoundByPrayer = 'adhan.soundByPrayer';
  static const adhanVibrate = 'adhan.vibrate';
  static const adhanBackground = 'adhan.background';
  static const adhanEarlyEnabled = 'adhan.earlyEnabled';
  static const adhanEarlyMinutes = 'adhan.earlyMinutes';
  static const adhanLocalUri = 'adhan.localUri';
  static const adhanLocalLabel = 'adhan.localLabel';
  static const countdownEnabled = 'adhan.countdown';
  static const qiyamAlarmEnabled = 'adhan.qiyam';

  /// دقائق تعديل وقت كل صلاة لمطابقة المسجد (سالب أو موجب).
  static String offset(String prayer) => 'settings.offset.$prayer';

  /// إبقاء الشاشة مضاءة أثناء القراءة (الافتراضي مفعّل).
  static const keepAwake = 'settings.keepAwake';

  static const quranLastSurah = 'quran.lastSurah';

  /// التشغيل المتتابع: الضغط على «استماع» عند آية يكمّل لآخر السورة.
  static const quranSequential = 'quran.sequentialPlayback';
  static const quranRecent = 'quran.recent';
  static const quranNotes = 'quran.notes';
  static const quranTafsirEdition = 'quran.tafsirEdition';
  static const quranLastAyah = 'quran.lastAyah';

  static String dhikrCount(String period, String id, String day) =>
      'adhkar.$period.$id.$day';
}
