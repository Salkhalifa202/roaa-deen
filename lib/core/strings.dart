/// نصوص التطبيق في مكان واحد (عربي فقط في هذه النسخة).
class S {
  const S._();

  static const appTitle = 'رُؤى';

  // التنقل
  static const navHome = 'الرئيسية';
  static const navTasbih = 'المسبحة';
  static const navAdhkar = 'الأذكار';
  static const navPrayer = 'المواقيت';
  static const navSettings = 'الإعدادات';
  static const navQuran = 'القرآن';
  static const navQibla = 'القبلة';
  static const quranComingSoon = 'فهرس السور والنص العثماني وحفظ علامة القراءة — المرحلة الجاية.';
  static const qiblaComingSoon = 'بوصلة القبلة باتجاه الكعبة من موقعك — المرحلة الجاية.';
  static const qiblaBearingOf = 'اتجاه القبلة من الشمال الحقيقي';
  static const qiblaBearingRef =
      'اتجاه القبلة من الشمال الحقيقي — مرجعي، والقراية الحالية مش دقيقة';
  static const qiblaNeedBetterReading =
      'مش هنديك زاوية تلفها وإحنا مش واثقين في القراية. ثبّت الموبايل بعيد عن '
      'المعادن، وحرّكه على شكل ٨ لو محتاج، وبعدين الاتجاه هيبان.';
  static const qiblaAccuracyLabel = 'دقة القراية';
  static const qiblaAccGood = 'دقة عالية';
  static const qiblaAccFair = 'دقة متوسطة';
  static const qiblaAccPoor = 'دقة ضعيفة';
  static const qiblaAccUnknown = 'بنقرأ…';
  static const qiblaAccUnavailable = 'البوصلة مش موثوقة هنا';
  static const qiblaHintWarmup = 'ثبّت الموبايل لحظة لحد ما القراية تستقر.';
  static const qiblaHintMetal =
      'فيه حديد أو مغناطيس قريب بيشوّه القراية: ابعد عن المعادن والأجهزة، وشيل الجراب لو فيه مغناطيس.';
  static const qiblaHintFigureEight =
      'حرّك الموبايل على شكل ٨ في الهوا كذا مرة لحد ما القراية تثبت.';
  static const qiblaHintFlat = 'خلّي الموبايل أفقي وثابت.';
  static const qiblaHintUnsupported =
      'المنطقة دي مجالها المغناطيسي الأفقي ضعيف جدًا، فالبوصلة المغناطيسية مش موثوقة فيها.';
  static const qiblaHintNoSensor = 'الجهاز ده مفيش فيه مستشعر مغناطيسي شغّال.';
  static const qiblaFacing = 'إنت في اتجاه القبلة';
  static const qiblaTurnRight = 'لفّ الموبايل';
  static const qiblaRight = 'يمين';
  static const qiblaDegrees = 'درجة';
  static const qiblaLeft = 'شمال';
  static const qiblaGuideTitle = 'إزاي تاخد قراية صح';
  static const qiblaGuideBody =
      'البوصلة بتعتمد على مغناطيسية الموبايل، وأي حديد أو مغناطيس جنبك بيحرّفها، '
      'ومفيش تطبيق يقدر يصلّح ده. ابعد عن المعادن والأجهزة، شيل الجراب لو فيه مغناطيس، '
      'وحرّك الموبايل على شكل ٨ لو القراية بتهتز.';
  static const qiblaDeclination = 'الانحراف المغناطيسي هنا';
  static const qiblaNoDeclination =
      'تصحيح الانحراف المغناطيسي مش متاح للتاريخ ده، فالاتجاه محسوب من الشمال المغناطيسي.';
  static const qiblaTrueNorthNote = 'الاتجاه محسوب من الشمال الحقيقي بعد تصحيح الانحراف المغناطيسي.';
  static const qiblaDistanceToKaaba = 'المسافة للكعبة';
  static const qiblaKm = 'كم';
  static const qiblaReading = 'بنقرأ المستشعرات…';
  static const quranTitle = 'القرآن الكريم';
  static const quranSourceLine = 'النص: مشروع تنزيل —';
  static const quranNotice =
      'النص العثماني من مشروع تنزيل (tanzil.net) منقول كما هو بدون أي تعديل. '
      'حقوق النشر ولاحظات الرخصة في ملف NOTICE داخل التطبيق.';
  static const continueReading = 'متابعة القراءة';
  static const quranSearch = 'بحث في القرآن';
  static const quranSearchHint = 'اكتب كلمة أو جزء من آية — البحث بيتجاهل التشكيل.';
  static const quranNoResults = 'مفيش نتائج مطابقة.';
  static const surahsTab = 'السور';
  static const juzsTab = 'الأجزاء';
  static const juzWord = 'الجزء';
  static const ayahWord = 'آية';
  static const meccan = 'مكية';
  static const medinan = 'مدنية';
  static const markSaved = 'تم حفظ علامة القراءة';
  static const textSmaller = 'تصغير الخط';
  static const textBigger = 'تكبير الخط';

  // الرئيسية
  static const greetingMorning = 'صباح الخير';
  static const greetingEvening = 'مساء الخير';
  static const nextPrayer = 'الصلاة القادمة';
  static const remaining = 'متبقي';
  static const quickActions = 'اختصارات';
  static const openTasbih = 'المسبحة';
  static const openMorningAdhkar = 'أذكار الصباح';
  static const openEveningAdhkar = 'أذكار المساء';
  static const locationDefault = 'الموقع الافتراضي';
  static const locationFallbackNote =
      'بنستخدم الموقع المحفوظ لأن إذن الموقع مش متاح — الاتجاه بيتحسب من المكان ده.';
  static const enableLocation = 'تحديد موقعي';
  static const prayerTimesToday = 'مواقيت اليوم';
  static const sectionTasbih = 'المسبحة الإلكترونية';
  static const sectionAdhkar = 'الأذكار اليومية';
  static const openFull = 'فتح';
  static const sleepTitle = 'أذكار النوم';

  // المسبحة
  static const tasbihHint = 'اضغط للعد';
  static const tasbihTarget = 'الهدف';
  static const tasbihReset = 'تصفير';
  static const tasbihSaved = 'آخر رقم محفوظ';
  static const tasbihDone = 'تم الهدف';
  static const tasbihFree = 'بلا هدف';
  static const tasbihPhrases = ['سبحان الله', 'الحمد لله', 'الله أكبر', 'لا إله إلا الله'];

  // الأذكار
  static const adhkarTitle = 'الأذكار';
  static const adhkarSourceLine = 'المصدر:';
  static const favourites = 'المفضلة';
  static const guidance = 'إرشاد';
  static const guidanceNote =
      'ده إرشاد من الكتاب، مش نص ذكر — مفيش عدّاد عليه.';
  static const favouritesEmpty =
      'لسه مفيش أذكار في المفضلة. اضغط النجمة جنب أي ذكر وهتلاقيه هنا.';
  static const favouriteAdd = 'أضف للمفضلة';
  static const favouriteRemove = 'إزالة من المفضلة';
  static const shareCard = 'مشاركة كارت';
  static const shareCardText = 'من أذكار';
  static const jumpIndex = 'فهرس الأرقام';
  static const prevSection = 'القسم السابق';
  static const nextSection = 'القسم التالي';
  static const sectionWord = 'القسم';
  static const hideTashkeel = 'إخفاء التشكيل';
  static const showTashkeel = 'إظهار التشكيل';
  static const digitalCopyNote = 'منقول من النسخة الرقمية لحصن المسلم';
  static const adhkarSearch = 'بحث في الأذكار';
  static const adhkarSearchHint = 'اكتب كلمة من الذكر — البحث بيتجاهل التشكيل.';
  static const aboutNotProofread =
      'الأبواب اللي جت من المستودع المفتوح (asellam/HisnElMuslim، رخصة MIT) '
      'ما اتراجعتش مننا نصًا نصًا. النص الأصلي للكتاب لصاحبه.';
  static const adhkarRepeat = 'التكرار';
  static const adhkarCounted = 'تم';
  static const adhkarDone = 'تمّ الذكر';
  static const adhkarTapToCount = 'اضغط للعد';
  static const adhkarSource = 'المصدر';
  static const adhkarReset = 'إعادة';

  // المواقيت
  static const prayerTitle = 'مواقيت الصلاة';
  static const fajr = 'الفجر';
  static const sunrise = 'الشروق';
  static const dhuhr = 'الظهر';
  static const asr = 'العصر';
  static const maghrib = 'المغرب';
  static const isha = 'العشاء';
  static const method = 'طريقة الحساب';
  static const location = 'الموقع';
  static const refresh = 'تحديث';
  static const locating = 'جاري تحديد الموقع…';
  static const locationDenied =
      'الموقع غير متاح — المواقيت محسوبة على القاهرة. فعّل الموقع من الإعدادات أو من إعدادات النظام.';
  static const prayerNow = 'الآن';
  static const nextPrayerIn = 'بعد';

  // الإعدادات
  static const settingsTitle = 'الإعدادات';
  static const appearance = 'المظهر';
  static const themeSystem = 'حسب النظام';
  static const themeLight = 'فاتح';
  static const themeDark = 'داكن';
  static const calculation = 'طريقة حساب المواقيت';
  static const asrMadhab = 'مذهب العصر';
  static const madhabShafi = 'الشافعي (الجمهور)';
  static const madhabHanafi = 'الحنفي';
  static const locationSection = 'الموقع';
  static const updateLocation = 'تحديث الموقع';
  static const about = 'عن التطبيق';
  static const qiblaCreditsTitle = 'حسابات القبلة';
  static const qiblaCreditsSubtitle = 'qibla_math · MIT · WMM2025 (NOAA)';
  static const qiblaCreditsBody =
      'Qibla maths: qibla_math 0.1.0 by Abdeldjalil Chougui, MIT licence.\n'
      'Magnetic declination: World Magnetic Model 2025 (WMM2025), NOAA/NCEI and '
      'British Geological Survey, public domain.\n'
      'Sensor readings: sensors_plus (BSD-3-Clause).\n\n'
      'The app computes the qibla bearing and the declination itself; nothing '
      'here is copied from a proprietary qibla service.';
  static const version = 'الإصدار';
  static const brandNote = 'هوية التطبيق: علامة ROAA';
  static const locationHint = 'يُستخدم الموقع لحساب المواقيت فقط، ولا يُرسل لأي جهة.';


  // التنبيهات والأذان
  static const adhanSection = 'الأذان والتنبيهات';
  static const adhanTitle = 'تنبيه الأذان';
  static const adhanSubtitle = 'إشعار بصوت عند دخول وقت كل صلاة';
  static const adhanPerPrayer = 'الصلوات اللي عايز تتنبّه لها';
  static const adhanSoundTitle = 'صوت التنبيه';
  static const adhanSoundSubtitle = 'لو قفلته، الإشعار ييجي من غير صوت';
  static const adhanStatusTitle = 'حالة التنبيه على الجهاز';
  static const adhanPermNotifications = 'إشعارات التطبيق';
  static const adhanPermExact = 'المنبهات الدقيقة';
  static const adhanPermBattery = 'استثناء من تحسين البطارية';
  static const adhanAllow = 'السماح';
  static const adhanGranted = 'مسموح';
  static const adhanMissing = 'مش مسموح';
  static const adhanWhyNotifications =
      'من غير إذن الإشعارات، أندرويد مش هيوريك تنبيه الأذان خالص.';
  static const adhanWhyExact =
      'أندرويد بيأجّل المنبهات العادية عشان البطارية، فالأذان ممكن يتأخر. '
      'المنبهات الدقيقة بتخلّي التنبيه يجي في وقته بالظبط.';
  static const adhanWhyBattery =
      'لو النظام حطّ التطبيق في وضع توفير البطارية، ممكن يمنع التنبيه. '
      'الاستثناء بيخلّي النظام يسيبه يشتغل في الخلفية.';
  static const adhanDeviceNote =
      'حتى لو الإعدادات دي كلها تمام: لو الموبايل على السايلنت أو «عدم الإزعاج»، '
      'أو الشركة المصنّعة (شاومي / أوبو / فيفو / سامسونج) قافلة تشغيل التطبيق في '
      'الخلفية، الصوت مش هيوصل. افتح إعدادات الجهاز وخلّي التطبيق مسموح يشتغل في '
      'الخلفية ومن غير تحسين بطارية.';
  static const adhanCountdownTitle = 'عدّاد الصلاة القادمة في شريط الإشعارات';
  static const adhanCountdownSubtitle =
      'إشعار ثابت في شريط الإشعارات بيعرض الصلاة القادمة ووقتها وعدّاد تنازلي، '
      'وبيتحرّك من النظام نفسه من غير ما التطبيق يصحّي. مقفول افتراضيًا لأنه '
      'إشعار دايم — فعّله لو عايزه.';
  static const adhanSoundPick = 'صوت الأذان';
  static const adhanSoundPreview = 'تجربة الصوت';
  static const adhanSoundDeviceNote = 'نغمة المنبه في الجهاز — مفيش ملف صوت مضمّن';
  /// بيتقال لحظة مسح تسجيل كانت صلوات بتستخدمه.
  static const adhanSoundDeletedMoved =
      'مسحت التسجيل، والصلوات دي رجعت لنغمة الجهاز:';

  static const adhanSoundFullNote =
      'التسجيل الكامل بيتشغّل في خدمة تشغيل في الخلفية عشان يكمّل لآخره حتى لو '
      'الشاشة مقفولة، والإشعار فيه زرار إيقاف. لو الموبايل على السايلنت أو '
      '«عدم الإزعاج» الصوت ممكن ما يطلعش.';
  static const adhanCreditsTitle = 'أصوات الأذان والتراخيص';
  static const adhanCreditsEmpty =
      'مفيش تسجيلات أذان مضمّنة حاليًا؛ التنبيه بيستخدم نغمة المنبه في الجهاز.';
  static const adhanScheduleNote =
      'الجدول محسوب لـ30 يوم قدام، وبيتجدّد كل مرة تفتح التطبيق.';
  static const adhanNoneSelected = 'مفيش صلاة مختارة، فمفيش تنبيه هيرن.';
  static const adhanUnsupported = 'التنبيهات مش متاحة على المنصة دي.';
  static const adhanChecked = 'تم الفحص';

  // عدّاد الإشعار
  static const countdownText = 'متبقي حتى الأذان';
  static const countdownTomorrow = 'متبقي حتى فجر بكرة';

  // تعديل دقائق المسجد
  static const offsetsTitle = 'ضبط دقائق المسجد';
  static const offsetsHint = 'عدّل كل صلاة لوحدها لحد ما تطابق مسجدك (±30 دقيقة).';
  static const offsetsAdjusted = 'معدّل';
  static const offsetsReset = 'تصفير التعديلات';
  static const minuteShort = 'دقيقة';

  // كارت الصلاة الذهبي
  static const sharePrayerCard = 'مشاركة كارت الصلاة';
  static const prayerCardNext = 'الصلاة القادمة';
  static const prayerCardFooter = 'تطبيق رُؤى';
  static const prayerCardShared = 'كارت الصلاة';

  // عام
  static const ok = 'حسنًا';
  static const cancel = 'إلغاء';
  static const retry = 'إعادة المحاولة';

  // الأذان — صوت لكل صلاة
  static const adhanPerPrayerTitle = 'صوت كل صلاة';
  static const adhanPerPrayerSubtitle =
      'كل صلاة ليها تسجيلها، ووقت الأذان بيتشغّل اللي اخترته لها.';
  static const adhanPrayerSoundPick = 'اختار الصوت';
  static const adhanPreviewStop = 'إيقاف المعاينة';
  static const adhanEarlyTitle = 'تنبيه قبل الأذان';
  static const adhanEarlySubtitle =
      'إشعار قصير قبل الأذان بدقايق، بقناته وصوته ونصه لوحده.';
  static const adhanLocalTitle = 'صوت من جهازك';
  static const adhanLocalNone = 'مفيش ملف مختار';
  static const adhanLocalMissing =
      'الصوت المختار مش متاح دلوقتي، هيستخدم نغمة الجهاز';
  static const adhanLocalPick = 'اختار ملف';
  static const adhanScreenTitle = 'أذان';
  static const adhanNow = 'حان الآن موعد أذان';
  static const adhanMute = 'كتم الصوت';
  static const adhanUnmute = 'إرجاع الصوت';

  /// دعاء بعد الأذان — النص زي ما المستخدم كتبه بالحرف، بالتشكيل.
  static const adhanDua =
      'اللَّهُمَّ رَبَّ هَذِهِ الدَّعْوَةِ التَّامَّةِ، وَالصَّلَاةِ الْقَائِمَةِ، آتِ مُحَمَّدًا الْوَسِيلَةَ وَالْفَضِيلَةَ، وَابْعَثْهُ مَقَامًا مَحْمُودًا الَّذِي وَعَدْتَهُ';
  static const adhanPreviewNote = 'معاينة — ده الصوت والخلفية اللي هيشتغلوا '
      'وقت الأذان.';
  static const adhanScreenStop = 'إيقاف الأذان';
  static const adhanPreviewScreen = 'معاينة صفحة الأذان';
  static const adhanVibrateTitle = 'اهتزاز مع الأذان';
  static const adhanVibrateSubtitle = 'المنبّه يهزّ الجهاز مع الصوت.';
  static const adhanBackgroundTitle = 'خلفية شاشة الأذان';
  static const adhanRightsButton = 'الحقوق والمصادر';
  static const adhanRightsBody = 'كل تسجيل بأصله ورخصته وكريدت صاحبه.';

  // القرآن — التلاوات والتنزيل
  static const quranListen = 'اسمع';
  static const quranPause = 'إيقاف مؤقت';
  static const quranClosePlayer = 'إغلاق المشغّل';
  static const quranReciterLabel = 'القارئ';
  static const quranChooseReciter = 'اختار القارئ والتلاوة';
  static const quranDownloadTitle = 'تنزيل السورة';
  static const quranDownloadAction = 'نزّل';
  static const quranSize = 'الحجم';
  static const quranSizeUnknown = 'الحجم غير معروف';
  static const quranDurationLabel = 'المدة';
  static const quranOfflineHint = 'بعد التنزيل بتشتغل بدون نت.';
  /// تحذير الباقة بيقول الرقم نفسه، مش تحذير عام.
  static String quranLargeFileHint(String size) =>
      'الملف ده هياخد $size من باقة النت بتاعتك — الأفضل تنزّله على الواي فاي.';
  static const quranOfflineBadge = 'متنزّلة';
  static const quranDeleteDownloadTitle = 'مسح التنزيل';
  static const quranDeleteDownloadBody =
      'الملف هيتشال من الجهاز. تقدر تنزّله تاني في أي وقت.';
  static const quranDeleteAction = 'امسح';
  static const quranDownloadsTitle = 'التنزيلات';
  static const quranDownloadsEmpty = 'مفيش سور متنزّلة للتلاوة دي.';
  static const quranDownloadsTotal = 'المساحة المستخدمة';
  static const quranDeleteAll = 'امسح الكل';
  static const quranPlayFailed = 'مش قادر أشغّل السورة دي دلوقتي';
  static const quranDownloadFailed = 'التنزيل وقف';
  static const quranCancelDownload = 'إلغاء التنزيل';
  static const quranCreditsTitle = 'مصادر التلاوات وحقوقها';
  static const quranCreditsButton = 'المصادر والحقوق';
}
