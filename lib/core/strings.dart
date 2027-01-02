/// نصوص التطبيق في مكان واحد، بالفصحى (عربي فقط في هذه النسخة).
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
  static const qiblaBearingOf = 'اتجاه القبلة من الشمال الحقيقي';
  static const qiblaBearingRef =
      'اتجاه القبلة من الشمال الحقيقي — مرجعي، والقراءة الحالية غير دقيقة';
  static const qiblaNeedBetterReading =
      'لن نعرض زاوية غير موثوقة. ثبّت الجهاز بعيداً عن المعادن، وحرّكه على شكل '
      'ثمانية عند الحاجة، ثم يظهر الاتجاه.';
  static const qiblaAccuracyLabel = 'دقة القراءة';
  static const qiblaAccGood = 'دقة عالية';
  static const qiblaAccFair = 'دقة متوسطة';
  static const qiblaAccPoor = 'دقة ضعيفة';
  static const qiblaAccUnknown = 'جارٍ القراءة…';
  static const qiblaAccUnavailable = 'البوصلة غير موثوقة هنا';
  static const qiblaHintWarmup = 'ثبّت الجهاز لحظة حتى تستقر القراءة.';
  static const qiblaHintMetal =
      'يوجد حديد أو مغناطيس قريب يشوّه القراءة: ابتعد عن المعادن والأجهزة، '
      'وأزل الغلاف إن كان يحتوي مغناطيساً.';
  static const qiblaHintFigureEight =
      'حرّك الجهاز على شكل ثمانية عدة مرات حتى تثبت القراءة.';
  static const qiblaHintFlat = 'اجعل الجهاز أفقياً وثابتاً.';
  static const qiblaHintUnsupported =
      'المجال المغناطيسي الأفقي في هذه المنطقة ضعيف جداً، فالبوصلة المغناطيسية '
      'غير موثوقة فيها.';
  static const qiblaHintNoSensor = 'لا يوجد في هذا الجهاز مستشعر مغناطيسي فعّال.';
  static const qiblaFacing = 'أنت في اتجاه القبلة';
  static const qiblaTurnRight = 'أدر الجهاز';
  static const qiblaRight = 'يميناً';
  static const qiblaDegrees = 'درجة';
  static const qiblaLeft = 'شمالاً';
  static const qiblaGuideTitle = 'كيف تأخذ قراءة صحيحة';
  static const qiblaGuideBody =
      'تعتمد البوصلة على مغناطيسية الجهاز، ويحرّفها أي حديد أو مغناطيس قريب، '
      'ولا يستطيع أي تطبيق تصحيح ذلك. ابتعد عن المعادن والأجهزة، وأزل الغلاف إن '
      'كان يحتوي مغناطيساً، وحرّك الجهاز على شكل ثمانية إن كانت القراءة مضطربة.';
  static const qiblaDeclination = 'الانحراف المغناطيسي هنا';
  static const qiblaNoDeclination =
      'تصحيح الانحراف المغناطيسي غير متاح لهذا التاريخ، فالاتجاه محسوب من '
      'الشمال المغناطيسي.';
  static const qiblaTrueNorthNote =
      'الاتجاه محسوب من الشمال الحقيقي بعد تصحيح الانحراف المغناطيسي.';
  static const qiblaDistanceToKaaba = 'المسافة إلى الكعبة';
  static const qiblaKm = 'كم';
  static const qiblaReading = 'جارٍ قراءة المستشعرات…';
  static const quranTitle = 'القرآن الكريم';
  static const surahIndexTitle = 'فهرس السور';
  static const pageWord = 'صفحة';
  static const indexStartsAt = 'يبدأ من سورة';
  static const quranSourceLine = 'النص: مشروع تنزيل —';
  static const quranNotice =
      'النص العثماني من مشروع تنزيل (tanzil.net) منقول كما هو دون أي تعديل. '
      'حقوق النشر ولاحظات الرخصة في ملف NOTICE داخل التطبيق.';
  static const continueReading = 'متابعة القراءة';
  static const quranMore = 'المزيد';
  static const quranJuz = 'الجزء';
  static const quranHizb = 'الحزب';
  static const quranRub = 'الربع';
  static const quranPage = 'الصفحة';
  static const quranSearch = 'بحث في القرآن';
  static const quranSearchHint = 'اكتب كلمة أو جزءاً من آية — يتجاهل البحث التشكيل.';
  static const quranNoResults = 'لا توجد نتائج مطابقة.';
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
  static const remaining = 'متبقٍّ';
  static const quickActions = 'اختصارات';
  static const openTasbih = 'المسبحة';
  static const openMorningAdhkar = 'أذكار الصباح';
  static const openEveningAdhkar = 'أذكار المساء';
  static const locationDefault = 'الموقع الافتراضي';
  static const locationFallbackNote =
      'نستخدم الموقع المحفوظ لأن إذن الموقع غير متاح — ويُحسب الاتجاه من هذا المكان.';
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
  static const tasbihDone = 'تم الهدف';
  static const tasbihFree = 'بلا هدف';
  static const tasbihPhrases = ['سبحان الله', 'الحمد لله', 'الله أكبر', 'لا إله إلا الله'];

  // الأذكار
  static const adhkarTitle = 'الأذكار';
  static const adhkarSourceLine = 'المصدر:';
  static const adhkarSourceNote =
      'النص منقول من نسخة رقمية: مستودع HisnElMuslim برخصة MIT، '
      'ولم يُقابل على طبعة مطبوعة.';

  static const favourites = 'المفضلة';
  static const guidance = 'إرشاد';
  static const guidanceNote = 'هذا إرشاد من الكتاب، وليس نص ذكر — لا عدّاد عليه.';
  static const favouritesEmpty =
      'لا توجد أذكار في المفضلة بعد. اضغط النجمة بجانب أي ذكر ليظهر هنا.';
  static const favouriteAdd = 'أضف إلى المفضلة';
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
  static const adhkarSearchHint = 'اكتب كلمة من الذكر — يتجاهل البحث التشكيل.';
  static const aboutNotProofread =
      'الأبواب المأخوذة من المستودع المفتوح (asellam/HisnElMuslim، رخصة MIT) '
      'لم تُراجع نصاً نصاً. النص الأصلي للكتاب لصاحبه.';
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
  static const locating = 'جارٍ تحديد الموقع…';
  static const locationDenied =
      'الموقع غير متاح — المواقيت محسوبة على القاهرة. فعّل الموقع من الإعدادات أو '
      'من إعدادات النظام.';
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
  static const aboutIntro =
      'رُؤى تطبيق للمصحف الشريف بتلوين التجويد، ومعه الأذكار ومواقيت الصلاة '
      'والقبلة والمسبحة والأدعية والأحاديث المختارة. لا يجمع شيئًا عن صاحبه، '
      'ولا يطلب حسابًا، ولا يعرض إعلانًا.';
  static const aboutFreeLine = 'تطبيق مجاني، غير ربحي، بلا إعلانات.';
  static const aboutContactTitle = 'للتواصل والدعم';
  static const aboutContactHint = 'لأي سؤال أو ملاحظة أو خطأ في التطبيق:';
  static const aboutSocialTitle = 'حسابات التواصل الاجتماعي';
  static const aboutCreditsNote = 'جزى الله القائمين على هذه المصادر خيرًا.';
  static const aboutLegalLink = 'نص التراخيص الكامل';
  static const aboutThanks = 'شكر وتقدير';
  static const aboutThanksTitle = 'شكر وتقدير (مصادر التطبيق):';
  static const aboutLegalHint = 'نص التراخيص الكامل وإشعارات المصادر';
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
  static const locationHint = 'يُستخدم الموقع لحساب المواقيت فقط، ولا يُرسل إلى أي جهة.';

  // التنبيهات والأذان
  static const adhanSection = 'الأذان والتنبيهات';
  static const adhanTitle = 'تنبيهات الأذان';
  static const adhanSubtitle = 'إشعار بصوت عند دخول وقت كل صلاة';
  static const adhanPerPrayer = 'الصلوات المفعّل لها التنبيه';
  static const adhanSoundTitle = 'صوت التنبيه';
  static const adhanSoundSubtitle = 'عند إيقافه، يصل الإشعار صامتاً';
  static const adhanStatusTitle = 'حالة التنبيه على الجهاز';
  static const adhanPermNotifications = 'إشعارات التطبيق';
  static const adhanPermExact = 'المنبهات الدقيقة';
  static const adhanPermBattery = 'استثناء من تحسين البطارية';
  static const adhanAllow = 'السماح';
  static const adhanGranted = 'مسموح';
  static const adhanMissing = 'غير مسموح';
  static const adhanWhyNotifications =
      'دون إذن الإشعارات لا يعرض أندرويد تنبيه الأذان إطلاقاً.';
  static const adhanWhyExact =
      'يؤجّل أندرويد المنبهات العادية حفاظاً على البطارية، فقد يتأخر الأذان. '
      'المنبهات الدقيقة تجعل التنبيه يصل في وقته تماماً.';
  static const adhanWhyBattery =
      'إذا وضع النظام التطبيق في توفير البطارية فقد يمنع التنبيه. الاستثناء '
      'يجعل النظام يتركه يعمل في الخلفية.';
  static const adhanDeviceNote =
      'حتى مع ضبط هذه الإعدادات: إذا كان الجهاز صامتاً أو في وضع عدم الإزعاج، أو '
      'كانت الشركة المصنّعة (شاومي / أوبو / فيفو / سامسونج) تمنع تشغيل التطبيق في '
      'الخلفية، فلن يصل الصوت. افتح إعدادات الجهاز واسمح للتطبيق بالعمل في '
      'الخلفية دون تحسين البطارية.';
  static const adhanCountdownTitle = 'عدّاد الصلاة القادمة في شريط الإشعارات';
  static const adhanCountdownSubtitle =
      'إشعار ثابت في شريط الإشعارات يعرض الصلاة القادمة ووقتها وعدّاداً تنازلياً، '
      'ويتحرّك من النظام دون إيقاظ التطبيق. مقفل افتراضياً لأنه إشعار دائم — '
      'فعّله إن أردت.';

  // «أصوات الأذان» — قايمة المؤذنين.
  static const mushafPagesMissing =
      'صفحات المصحف غير محمّلة على الجهاز. نزّلها مرة واحدة وتبقى محفوظة.';
  static const mushafPagesProgress = 'المتنزّل:';
  static const mushafPagesDownload = 'نزّل صفحات المصحف';
  static const mushafPagesRetry = 'إعادة المحاولة';
  static const adhanToggleOn = 'أُفعِل أذان هذه الصلاة';
  static const adhanToggleOff = 'أُعطِل أذان هذه الصلاة';
  static const adhanMuezzinsTitle = 'أصوات الأذان';
  static const adhanMuezzinsNote = 'التسجيلات المتاحة:';
  static const adhanMuezzinReady = 'تسجيل كامل';
  static const adhanMuezzinNoRecording = 'التسجيل غير متاح بعد';
  static const adhanMuezzinSoon = 'قريبًا';
  static const adhanMuezzinPick = 'اختر صوت المؤذن';
  static const adhanCurrentMuezzin = 'المؤذن الحالي';
  static const adhanAllMuezzins = 'كل المؤذنين';
  static const adhanSetAsMuezzin = 'تعيين كمؤذن';

  static const adhanMuezzinPlay = 'استماع';
  static const adhanMuezzinStop = 'إيقاف';
  static const adhanMuezzinSelected = 'أصبح أذانك:';
  static const adhanMuezzinsLicence =
      'التسجيلات المتاحة مضمّنة بترخيص مكتوب في صفحة «عن التطبيق». '
      'والذي لم يُضَف له تسجيل بعد نحاول الحصول على ترخيصه، ولا نضع صوت مؤذن آخر مكانه.';
  static const adhanSoundPick = 'مكتبة الأصوات';
  static const adhanSoundPreview = 'تجربة الصوت';
  static const adhanSoundDeviceNote = 'لا يوجد ملف صوت مخصّص';

  /// يُقال لحظة مسح تسجيل كانت صلوات تستخدمه.
  static const adhanSoundDeletedMoved =
      'تم مسح التسجيل، وعادت هذه الصلوات إلى نغمة الجهاز:';

  static const adhanSoundFullNote =
      'يُشغّل الأذان كاملاً في الخلفية حتى عند قفل الشاشة، والإشعار فيه زر إيقاف. '
      'وقد لا يصل الصوت إذا كان الجهاز صامتاً أو في وضع عدم الإزعاج.';
  static const adhanCreditsTitle = 'أصوات الأذان والتراخيص';
  static const adhanCreditsEmpty =
      'لا توجد تسجيلات أذان مضمّنة حالياً؛ يستخدم التنبيه نغمة المنبه في الجهاز.';
  static const adhanScheduleNote =
      'الجدول محسوب لثلاثين يوماً قادمة، ويتجدّد كل مرة تفتح التطبيق.';
  static const adhanNoneSelected = 'لم تُحدَّد صلاة، فلا تنبيه.';
  static const adhanUnsupported = 'التنبيهات غير متاحة على هذه المنصة.';
  static const adhanChecked = 'تم الفحص';

  // عدّاد الإشعار
  static const countdownText = 'متبقٍ حتى الأذان';
  static const countdownTomorrow = 'متبقٍ حتى فجر الغد';

  // تعديل دقائق المسجد
  static const offsetsTitle = 'ضبط دقائق المسجد';
  static const offsetsHint =
      'عدّل كل صلاة على حدة حتى تطابق مسجدك (±٣٠ دقيقة).';
  static const offsetsAdjusted = 'معدّل';
  static const offsetsReset = 'تصفير التعديلات';
  static const minuteShort = 'دقيقة';

  // كارت الصلاة الذهبي
  static const sharePrayerCard = 'مشاركة كارت الصلاة';
  static const prayerCardNext = 'الصلاة القادمة';
  static const prayerCardFooter = 'تطبيق رُؤى';
  static const prayerCardShared = 'كارت الصلاة';

  // عام
  static const ok = 'حسناً';
  static const cancel = 'إلغاء';
  static const close = 'إغلاق';
  static const save = 'حفظ';
  static const retry = 'إعادة المحاولة';

  // الأذان — صوت لكل صلاة
  static const adhanPerPrayerTitle = 'صوت كل صلاة';
  static const adhanPerPrayerSubtitle =
      'لكل صلاة تسجيلها، ووقت الأذان يُشغّل ما اخترته لها.';
  static const adhanPrayerSoundPick = 'اختر الصوت';
  static const adhanPreviewStop = 'إيقاف المعاينة';
  static const adhanEarlyTitle = 'التنبيه المبكر';
  static const adhanEarlySubtitle =
      'إشعار قصير قبل الأذان بدقائق، بقناته وصوته ونصه المستقل.';
  static const adhanLocalTitle = 'صوت من جهازك';
  static const adhanLocalNone = 'لم يتم اختيار ملف صوتي';
  static const adhanLocalMissing =
      'الصوت المختار غير متاح حالياً، وستُستخدم نغمة الجهاز';
  static const adhanLocalPick = 'اختر ملفاً';
  static const adhanScreenTitle = 'أذان';
  static const adhanNow = 'حان الآن موعد أذان';
  static const adhanMute = 'كتم الصوت';
  static const adhanUnmute = 'إرجاع الصوت';

  /// دعاء بعد الأذان — النص كما كتبه المستخدم بالحرف، بالتشكيل.
  static const adhanDua =
      'اللَّهُمَّ رَبَّ هَذِهِ الدَّعْوَةِ التَّامَّةِ، وَالصَّلَاةِ الْقَائِمَةِ، آتِ مُحَمَّدًا الْوَسِيلَةَ وَالْفَضِيلَةَ، وَابْعَثْهُ مَقَامًا مَحْمُودًا الَّذِي وَعَدْتَهُ';
  static const adhanPreviewNote = 'معاينة — هذا هو الصوت والخلفية اللذان '
      'سيعملان وقت الأذان.';
  static const adhanScreenStop = 'إيقاف الأذان';
  static const adhanPreviewScreen = 'معاينة صفحة الأذان';
  static const adhanVibrateTitle = 'اهتزاز مع الأذان';
  static const adhanVibrateSubtitle = 'يهتز الجهاز مع الصوت.';
  static const adhanBackgroundTitle = 'خلفية شاشة الأذان';
  static const adhanRightsButton = 'الحقوق والمصادر';
  static const adhanRightsBody = 'كل تسجيل بأصله ورخصته واسم صاحبه.';

  // القرآن — التلاوات والتنزيل
  static const quranListen = 'استمع';
  static const quranPause = 'إيقاف مؤقت';
  static const quranClosePlayer = 'إغلاق المشغّل';
  static const quranReciterLabel = 'القارئ';
  static const quranChooseReciter = 'اختر القارئ والتلاوة';
  static const quranDownloadTitle = 'تنزيل السورة';
  static const quranDownloadAction = 'تنزيل';
  static const quranSize = 'الحجم';
  static const quranSizeUnknown = 'الحجم غير معروف';
  static const quranDurationLabel = 'المدة';
  static const quranOfflineHint = 'تعمل بعد التنزيل دون إنترنت.';

  /// تحذير الباقة يقول الرقم نفسه، لا تحذيراً عاماً.
  static String quranLargeFileHint(String size) =>
      'سيأخذ هذا الملف $size من باقة الإنترنت — يُفضّل تنزيله على الواي فاي.';
  static const quranOfflineBadge = 'محمّلة';
  static const quranDeleteDownloadTitle = 'مسح التنزيل';
  static const quranDeleteDownloadBody =
      'سيُزال الملف من الجهاز، ويمكنك تنزيله مرة أخرى في أي وقت.';
  static const quranDeleteAction = 'مسح';
  static const quranDownloadsTitle = 'التنزيلات';
  static const quranDownloadsEmpty = 'لا توجد سور محمّلة لهذه التلاوة.';
  static const quranDownloadsTotal = 'المساحة المستخدمة';
  static const quranDeleteAll = 'مسح الكل';
  static const quranPlayFailed = 'تعذّر تشغيل هذه السورة الآن';
  static const quranDownloadFailed = 'توقف التنزيل';
  static const quranCancelDownload = 'إلغاء التنزيل';
  static const quranCreditsTitle = 'مصادر التلاوات وحقوقها';
  static const quranCreditsButton = 'المصادر والحقوق';

  // الشريط الجانبي في صفحة المصحف
  static const railMushaf = 'المصحف';
  static const railText = 'النص';
  static const railTafsir = 'التفسير';
  static const railSearch = 'بحث';
  static const railAutoScroll = 'تمرير تلقائي';
  static const railSplit = 'مقسم';

  // التفسير
  static const tafsirTitle = 'تفسير الآية';
  static const tafsirEmpty = 'لا يوجد نص لهذه الآية في هذا التفسير.';
  static const tafsirFailed =
      'تعذّر جلب التفسير الآن — تحقّق من الاتصال ثم أعد المحاولة.';
  static const ayahMarkAction = 'حفظ علامة القراءة';

  // أسماء الله الحسنى
  static const asmaTitle = 'أسماء الله الحسنى';
  static const asmaSubtitle =
      'أسماء الله الحسنى الثابتة في الكتاب والسنة، وشرح كل اسم منسوب إلى صفحته.';
  static const asmaNoText = 'لا يوجد شرح لهذا الاسم في هذا الكتاب.';

  static String asmaAttribution(String page) => page.isEmpty
      ? 'من كلام الشيخ عبد الرحمن السعدي، نقله عبيد العبيد في تفسير أسماء الله الحسنى.'
      : 'من كلام الشيخ عبد الرحمن السعدي، نقله عبيد العبيد في تفسير أسماء الله الحسنى، $page.';
  static const asmaOpen = 'أسماء الله الحسنى';

  /// الآية اللي منها الشرح، زي «57:3».
  static String asmaVerse(String key) => 'الآية $key';

  // الرقية الشرعية
  static const ruqyaTitle = 'الرقية الشرعية';
  static const ruqyaSubtitle =
      'آيات من كتاب الله تُقرأ على المريض، والنص كما هو في مصحف التطبيق.';
  static const ruqyaOpen = 'الرقية الشرعية';
  static const ruqyaSunnahTitle = 'من السنة';

  // آية وحديث اليوم
  static const dailyTitle = 'آية وحديث اليوم';
  static const dailyVerseTitle = 'آية اليوم';
  static const dailyHadithTitle = 'حديث اليوم';
  static const dailyShare = 'مشاركة';

  // بطاقات المناسبات
  static const occasionsTitle = 'بطاقات المناسبات';
  static const occasionsSubtitle =
      'كروت تهنئة للجمعة ورمضان والعيدين، لكل واحدة آية من كتاب الله وحديث من الصحيحين بموضعهما.';
  static const occasionsOpen = 'بطاقات المناسبات';

  // جوامع الدعاء
  static const duasTitle = 'جوامع الدعاء';
  static const duasSubtitle =
      'أدعية القرآن الكريم كما هي في مصحف التطبيق، والأدعية النبوية الجامعة من الصحيحين بمواضعها.';
  static const duasQuranTab = 'أدعية القرآن';
  static const duasSunnahTab = 'الأدعية النبوية';
  static const duasOpen = 'جوامع الدعاء';

  static const quranRecentTitle = 'آخر مواضع القراءة';
  static const rubsTab = 'الأرباع';
  static const hizbsTab = 'الأحزاب';
  static const hizbWord = 'الحزب';
  static const ayahNoteAction = 'ملاحظة';
  static const ayahNoteHint = 'اكتب ملاحظتك تحت الآية';
  static const ayahColourMarkAction = 'علامة ملوّنة';
  static const ayahShareAction = 'مشاركة الآية';
  static const memModeTitle = 'وضع الحفظ';
  static const tajweedTitle = 'التجويد';
  static const tajweedLegendTitle = 'قواعد التجويد لرواية حفص عن عاصم';
  static const tajweedBanner =
      'وضع قراءة مستقل: يُعرض هنا نص التجويد كما ورد من Quran.com، وليس نص المصحف الأساسي في التطبيق.';
  static const tajweedSeparateNote =
      'هذا الوضع مستقل بنصه، ولا يغيّر نص المصحف. التلوين يبيّن القاعدة المنطبقة على الحرف.';
  static const tajweedSilentNote =
      'الهمزة واللام الشمسية والحروف غير المنطوقة لا تأخذ لونًا، لأن اللون هنا يدل على كيفية النطق.';
  static const tajweedSourceNote =
      'النص والتلوين من Quran.com (uthmani_tajweed). لا تعديل ولا تطبيع للنص داخل التطبيق.';
  static const tajweedLoadFailed = 'نص التجويد غير محمّل على الجهاز.';
  static const memFromHere = 'احفظ من هذه الآية';
  static const memFrom = 'من الآية';
  static const memTo = 'إلى الآية';
  static const memDoneButton = 'تمّ';
  static const memPrevious = 'السابق';
  static const memHideText = 'إخفاء النص';
  static const memShowText = 'إظهار النص';
  static const memTapToReveal = 'اضغط لكشف الآية';
  static const memRangeDone = 'انتهى النطاق — راجعه من البداية.';
  static const notesTitle = 'ملاحظاتي';
  static const rubWord = 'الربع';
  static const drivingTitle = 'وضع القيادة';
  static const drivingPrevious = 'السورة السابقة';
  static const drivingNext = 'السورة التالية';

  // النسخ الاحتياطي
  static const backupTitle = 'نسخة احتياطية';
  static const backupNote =
      'ملف صغير فيه خطط الختمة وسجل العبادات وآخر مواضع القراءة والعدادات '
      'والإعدادات. الموقع غير مشمول، ويُحدَّد من جديد على أي جهاز.';
  static const backupExport = 'تصدير';
  static const backupRestore = 'استرجاع';
  static const backupPasteHint = 'الصق نص النسخة هنا';
  static const backupRestored = 'تم استرجاع المفاتيح:';
  static const backupInvalid = 'هذا النص ليس نسخة صالحة من رُؤى.';

  // حاسبة الزكاة
  static const zakatTitle = 'حاسبة الزكاة';
  static const zakatSubtitle =
      'زكاة المال والذهب. النصاب ٨٥ جرامًا من الذهب بسعر اليوم الذي تدخله، والزكاة ٢٫٥٪.';
  static const zakatCash = 'المال السائل (نقد + حساب بنكي)';
  static const zakatGoldPrice = 'سعر جرام الذهب اليوم';
  static const zakatGoldGrams = 'وزن الذهب الذي تملكه (جرام)';
  static const zakatResult = 'النتيجة';
  static const zakatNisab = 'النصاب';
  static const zakatTotal = 'إجمالي مالك';
  static const zakatDue = 'الزكاة الواجبة';
  static const zakatBelowNisab = 'مالك أقل من النصاب، فلا زكاة فيه.';
  static const zakatNote =
      'الحساب على سعر الذهب الذي تدخله، والتطبيق لا يجلب أسعارًا لحظية. '
      'تُخصم الديون والحاجات الأساسية قبل الحساب، وهذا تقدير يرجع إلى الفقيه.';
  static const zakatCurrency = 'ج.م';
  static const zakatOpen = 'حاسبة الزكاة';

  // التقويم والصيام
  static const calendarTitle = 'التقويم';
  static const calendarSubtitle =
      'التاريخ الهجري والميلادي، وأيام الصيام المستحبة القادمة.';
  static const calendarToday = 'اليوم';
  static const calendarFasting = 'صيام مستحب قادم';
  static const calendarNoFasting = 'لا توجد أيام صيام قريبة.';
  static const calendarMonday = 'صيام الاثنين';
  static const calendarThursday = 'صيام الخميس';
  static const calendarWhiteDays = 'الأيام البيض (١٣ و١٤ و١٥)';
  static const calendarReminderNight = 'التنبيه ليلة';
  static const calendarNote =
      'التواريخ الهجرية تقديرية بحساب أم القرى، وبداية الشهر تُحدَّد بالرؤية.';
  static const calendarOpen = 'التقويم والصيام';

  // أقرب مسجد
  static const mosqueOpen = 'أقرب مسجد';
  static const mosqueSubtitle = 'يفتح خرائط جوجل على المساجد القريبة منك.';

  // سجل العبادات اليومي
  static const worshipTitle = 'سجل العبادات اليومي';
  static const worshipMorning = 'أذكار الصباح';
  static const worshipEvening = 'أذكار المساء';
  static const worshipQuran = 'الورد القرآني';

  // ختمة القرآن
  static const khatmaTitle = 'ختمة القرآن';
  static const khatmaSubtitle =
      'حدّد عدد الأيام التي تريد الختم فيها، ويحسب التطبيق وردك اليومي بالصفحات ويتابعه معك.';
  static const khatmaOpen = 'ختمة القرآن';
  static const khatmaPlanDays = 'المدة (أيام)';
  static const khatmaPerDay = 'وردك اليومي';
  static const khatmaToday = 'ورد اليوم';
  static const khatmaDone = 'تم ورد اليوم';
  static const khatmaStart = 'ابدأ الختمة';
  static const khatmaReset = 'إعادة الضبط';
  static const khatmaFinish = 'الختمة المتوقعة';
  static const khatmaProgress = 'التقدم';
  static const khatmaDay = 'يوم';
  static const khatmaPage = 'صفحة';

  // كارت الصلاة القادمة
  static const prayerShare = 'مشاركة موعد الصلاة';

  // الأربعين النووية
  static const nawawiTitle = 'الأربعين النووية';
  static const nawawiSubtitle =
      'الأربعون حديثًا التي جمعها الإمام النووي، بنصها مشكولًا كما في الصفحة، '
      'وتخريجها من كلامه، وشرحها من كلام ابن رجب الحنبلي منسوبًا له.';
  static const nawawiOpen = 'الأربعين النووية';
  static String nawawiHadithLabel(String ordinal) => 'الحديث $ordinal';
  static const nawawiOutsideSahihayn =
      'ليس في الصحيحين — التخريج من المجموعة المذكورة';
  static const nawawiTakhrijTitle = 'تخريج النووي';
  static const nawawiSharhTitle = 'شرح ابن رجب';
  static const nawawiShare = 'مشاركة';
  static const nawawiSourceTitle = 'المصدر';
  static const nawawiEditionsTitle = 'الطبعات';

  // خلفية القراءة والتمرير التلقائي
  // السنن المهجورة
  // التراخيص
  static const legalTitle = 'التراخيص والمصادر';
  static const legalLoadFailed = 'تعذّر تحميل نص التراخيص من ملفات التطبيق.';

  // الأوسمة
  static const badgesTitle = 'الأوسمة';
  static const badgesSubtitle =
      'أوسمة تُحسب من سجل العبادات ومن الختمة وقت فتح الشاشة، بلا عدّاد جديد '
      'ولا إشعارات. الوسم يتحقّق بشرطه المكتوب تحته.';
  static const badgesWorship = 'سجل العبادات';
  static const badgesKhatma = 'الختمة';
  static const badgesAchieved = 'تحقّق';
  static const badgesOf = 'من';

  static const sunanTitle = 'سنن مهجورة';
  static const sunanOpen = 'سنن مهجورة';
  static const sunanSubtitle = 'سنن يومية بنصوصها من صحيح البخاري، برقمها وطبعتها.';
  static const sunanHadithWord = 'حديث';
  static const sunanEmpty = 'لا توجد سنن محمّلة.';
  static const sujudTitle = 'سجود السهو';
  static const sujudOpen = 'سجود السهو';
  static const sujudSubtitle = 'متن المقنع لابن قدامة، بالنص وبصفحته.';
  static const sujudSource = 'المقنع لابن قدامة، تحقيق التركي';
  static const sujudEmpty = 'لا توجد نصوص محمّلة.';
  static const qiyamLabel = 'الثلث الأخير';
  static const qiyamTitle = 'الثلث الأخير من الليل';
  static const qiyamAlarm = 'منبّه القيام';
  static const qiyamAlarmHint =
      'منبّه هادئ عند بداية الثلث الأخير، دون صوت أذان.';
  static const qiyamMethod =
      'يُحسب من المغرب إلى الفجر: الفجر ناقص ثلث طول الليل.';
  static const listenTitle = 'استماع';
  static const listenSequential = 'التشغيل المتتابع';
  static const listenSequentialHint =
      'الاستماع يبدأ من الآية المختارة ويتابع تلقائيًا إلى آخر السورة. '
      'أوقفه لاختيار النطاق في كل مرة.';
  static const listenSequentialStarted = 'التشغيل من الآية';
  static const listenRangeAction = 'نطاق تاني';
  static const listenThisAyah = 'هذه الآية';
  static const listenToEnd = 'من هنا لآخر السورة';
  static const listenWholeSurah = 'السورة كاملة';

  /// ربع الحزب: ٢٤٠ ربعًا في المصحف، وكل حزب ٤ أرباع.
  static const listenRub = 'الربع/الحزب';
  static const listenPage = 'من هنا لآخر الصفحة';
  static const listenJuz = 'من هنا لآخر الجزء';
  static const listenCustom = 'نطاق مخصّص';
  static const listenFrom = 'من الآية';
  static const listenTo = 'إلى الآية';
  static const listenUnavailable =
      'هذه التلاوة غير متاحة آية بآية؛ الاستماع إليها على مستوى السورة.';
  static const listenWithinSurahNote =
      'النطاق يُشغَّل داخل هذه السورة؛ وإذا امتدت الصفحة أو الجزء بعدها، '
      'يتوقف التشغيل عند آخر آية فيها.';
  static const khatmDuaTitle = 'دعاء ختم القرآن';
  static const khatmDuaOpen = 'دعاء الختم';

  /// لينك هادي في آخر صفحة دعاء الختم: كل الكلام العلمي وراه.
  static const khatmDuaAbout = 'عن الدعاء';

  // ---- التحقق من تذكيرات الصلاة ----
  static const checkTitle = 'التحقق من تذكيرات الصلاة';
  static const checkSubtitle =
      'قائمة واحدة تتأكد أن كل ما يحتاجه الأذان مفعَّل على جهازك.';
  static const checkNotifications = 'إذن الإشعارات';
  static const checkNotificationsHint =
      'الإشعارات غير مسموحة للتطبيق، فلن يظهر تنبيه الصلاة.';
  static const checkUnsupported =
      'هذا الجهاز لا يدعم قناة التنبيهات المطلوبة.';
  static const checkExactAlarm = 'المنبّه الدقيق';
  static const checkExactAlarmHint =
      'النظام يمنع المنبّهات الدقيقة، وقد يتأخر التنبيه أو لا يصل.';
  static const checkBattery = 'استثناء من تحسين البطارية';
  static const checkBatteryHint =
      'توفير البطارية قد يوقف التنبيه في الخلفية. يُستحسن استثناء التطبيق.';
  static const checkAdhanOn = 'تنبيهات الأذان مفعَّلة';
  static const checkAdhanOnHint = 'تنبيهات الأذان مغلقة من إعدادات التطبيق.';
  static const checkSoundOn = 'صوت التنبيه مفتوح';
  static const checkSoundOnHint =
      'صوت التنبيه مغلق، سيصل الإشعار صامتًا.';
  static const checkPrayers = 'صلوات مفعَّلة';
  static const checkPrayersHint = 'لا توجد صلاة مفعَّلة لتنبيه الأذان.';
  static const checkOfFive = 'من خمس صلوات';
  static const checkOk = 'مفعَّل وجاهز.';
  static const checkAllow = 'سماح';
  static const checkOpen = 'فتح الإعدادات';
  static const checkAllGood = 'كل شيء جاهز';
  static const checkNeedsWork = 'يحتاج انتباهك';
  static const checkOf = 'من';
  static const checkAgain = 'إعادة التحقق';
  static const keepAwakeTitle = 'إبقاء الشاشة مضاءة أثناء القراءة';
  static const keepAwakeNote =
      'الشاشة لا تنطفئ وحدها وأنت تقرأ. يتوقف عند الخروج من صفحة المصحف.';

  static const listenGapNone = 'بدون فاصل';
  static const listenSpeed = 'السرعة';
  static const listenRepeat = 'تكرار';
  static const listenPlaying = 'يُقرأ الآن';
  static const quranStarred = 'المفضّلة';
  static const quranStarAdd = 'إضافة للمفضّلة';
  static const quranStarRemove = 'إزالة من المفضّلة';
  static const ayahCopyPlain = 'نسخ الآية بدون تشكيل';
  static const ayahCopyFull = 'نسخ الآية بالتشكيل';
  static const ayahCopied = 'نُسخ';
  static const readerToneTitle = 'خلفية القراءة';
  static const readerToneDay = 'نهار — بيضاء';
  static const readerToneCream = 'ورقية — كريمية';
  static const readerToneNight = 'ليل — داكنة';
  static const readerAutoScroll = 'تمرير تلقائي';
  static const readerAutoScrollStop = 'إيقاف التمرير';
}
