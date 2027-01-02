# مصادر الأصول (Asset sources)

كل ملف صوت أو صورة أو خط في التطبيق مسجّل هنا بالمصدر وتاريخ التحميل والحجم.
القرار: صاحب التطبيق (سيد خليفة) أجاز استخدام أي مصدر، والملفات اللي مش عليها
رخصة صريحة تتسجل هنا كده بالحرف، وتتخزن في مستودع `roaa-audio` مش جوّه الـAPK
عشان تتشال أو تتغيّر من غير إعادة بناء.

## تسجيلات الأذان

| الملف | المؤذن | المصدر | الرخصة | المدة | الحجم | تاريخ التحميل |
|---|---|---|---|---|---|---|
| adhan_qassas.m4a | محمد بن مروان قصاص | https://youtu.be/MzkQR4_QiZY (قدّمه المالك) | لا رخصة — بقرار المالك | ٤:٠٦ | 4.98MB | 2027-01-02 |
| adhan_qatami.m4a | ناصر القطامي | قدّمه المالك | لا رخصة — بقرار المالك | ٢:١٥ | — | 2027-01-02 |
| adhan_suraihi.mp3 | عبد المجيد السريحي | https://archive.org/details/abdulmajid-al-suraihi-hayya-ala-salah-adhan-clip | Public Domain Mark 1.0 | ١:٣٨ | — | 2027-01-02 |
| adhan_makkah.mp3 | أذان فجر مكة | https://archive.org/details/28MayFajrAdhanMakkah | CC0 1.0 | ٤:٤٨ | 4.70MB | 2027-01-02 |
| adhan_madani.mp3 | المسجد النبوي | https://prayertime.live/audio/adhan/031-adhan-al-haram-al-madani-1.mp3 | لا رخصة صريحة — بقرار المالك | ٣:٠٩ | 755KB | 2027-01-02 |
| adhan_abdulbasit.mp3 | عبد الباسط عبد الصمد | https://prayertime.live/audio/adhan/017-abdulbasit-abdusamad-1.mp3 | لا رخصة صريحة — بقرار المالك | ٣:٥٩ | 956KB | 2027-01-02 |
| adhan_aqsa.mp3 | المسجد الأقصى | https://prayertime.live/audio/adhan/030-adhan-al-aqsa.mp3 | لا رخصة صريحة — بقرار المالك | ٢:٣١ | 604KB | 2027-01-02 |
| adhan_nafees.mp3 | أحمد النفيس | https://prayertime.live/audio/adhan/068-ahmad-al-nafees.mp3 | لا رخصة صريحة — بقرار المالك | ٣:٢٦ | 1.65MB | 2027-01-02 |
| adhan_haramfajr.mp3 | الحرم المكي (فجر) | https://prayertime.live/audio/adhan/038-adhan-fajr-al-haram-al-maki.mp3 | لا رخصة صريحة — بقرار المالك | ٣:٤٠ | 881KB | 2027-01-02 |

الملفات محفوظة في مستودع `roaa-audio` مع بصمة sha256 والمدة في `index.json`.

## الأعلام

`assets/flags/*.png` — من https://flagcdn.com/w160/<code>.png (160×107)،
تاريخ التحميل 2027-01-02. الاستخدام: شعارات أعلام في شبكة المؤذنين.

## الخطوط

- Cairo (واجهة) — Google Fonts، رخصة OFL.
- Amiri (نصوص دينية، احتياطي) — OFL.
- Scheherazade New — OFL، مسجّل لكن غير مُفعّل (عيب في رسم النقطتين).

## صفحات المصحف

604 صفحة webp من مستودع `roaa-audio` (`pages/`)، مع فهرس sha256.

| adhan_egypt.mp3 | أذان الفجر من القاهرة | https://prayertime.live/audio/adhan/040-adhan-fajr-cairo-egypt.mp3 | لا رخصة صريحة — بقرار المالك | ٤:٠٤ | 980KB | 2027-01-02 |
| adhan_afasy.mp3 | مشاري راشد العفاسي | https://prayertime.live/audio/adhan/154-mishary-rashid-alafasy.mp3 | لا رخصة صريحة — بقرار المالك | ٢:٣٣ | 616KB | 2027-01-02 |
| adhan_dughairi.mp3 | حمد الدغيري | https://prayertime.live/audio/adhan/119-hamad-al-daghriri.mp3 | لا رخصة صريحة — بقرار المالك | ٣:١١ | 1.53MB | 2027-01-02 |
| adhan_yamani.mp3 | وديع حمادي اليماني | https://prayertime.live/audio/adhan/221-wadi-hamad-al-yamani.mp3 | لا رخصة صريحة — بقرار المالك | ٣:١٧ | 1.58MB | 2027-01-02 |

## شريط السورة (base.webp)

| الملف | المصدر | الترخيص | التاريخ |
|---|---|---|---|
| `assets/quran/surah_bands/base.webp` | QUL (Tarteel) — «Surah header images / base band» — https://qul.tarteel.ai/resources/font | CC BY 4.0 (QUL) — الرسم نفسه لمجمع الملك فهد | ٢ يناير ٢٠٢٧ |
| `assets/quran/surah_bands/names/nNNN.webp` | QUL — خط أسماء السور | CC BY 4.0 | ٣٠ ديسمبر ٢٠٢٦ |

الشريط المستخدم في القراءة هو `base.webp` (أرضية سيج فاتحة، إطار أخضر غامق
مزدوج، أرابيسك بزهور ماجنتا في التلتين، وكارتو شة فاتحة في النص باسم السورة
بالأخضر الغامق). بلاج رقم الصفحة من رسمنا.

## النسخة العادية (من غير تلوين التجويد)

| الملف | المصدر | الترخيص | التاريخ |
|---|---|---|---|
| `assets/quran-pages-sample-plain/p00N.png` | https://github.com/SakinaDevGroup/mushaf-madani-cdn (light) | نفس ترخيص النسخة الملوّنة | ٢ يناير ٢٠٢٧ |

- الفهرس بالبصمات: `roaa-audio/pages/index-plain.json` (٦٠٤ صفحة، ١٢٢٫٣ ميجا،
  sha256 لكل صفحة) — نفس مسار التنزيل والتحقّق بتاع النسخة الملوّنة.
- الصفحتين بنفس المقاس ١٠٨٠×٢١٦٠ ونفس مكان كل سطر، فالمفتاح بيبدّل بينهم
  من غير ما القارئ يضيّع مكانه.
- مفيش أي تنزيل بيحصل قبل ما المستخدم يقفل التلوين؛ ولحد ما صفحة تتنزّل،
  الصفحة الملوّنة بتفضل معروضة.

## بيانات المتشابهات

| الملف | المصدر | الترخيص | التاريخ |
|---|---|---|---|
| `assets/quran/mutashabihat.json` | https://github.com/ahmadjz/quran-mutashabihat (v11) | CC0 للبيانات | ٢ يناير ٢٠٢٧ |

- الملف فيه **إحداثيات ومصادر بس**: أرقام الآيات، وأرقام الكلمات المختلف
  عليها، والمراجع (كتاب وصفحة). مفيش نص قرآن منسوخ من المجموعة: نص كل آية
  بيتعرض من `assets/quran/uthmani.txt` بتاعنا، فلذلك شروط ترخيص تنزيل
  ما بتنطبقش على نسختنا.
- تحفّظ المجموعة محفوظ زي ما هو ومعروض في الشاشة: إحداثيات مراجَعة، ليست
  تأييدًا علميًا، وغير شاملة.
- «الجدول الذهبي» لمركز تفسير **مش** مصدرنا: مفيش نسخة مفتوحة منه، والكارت
  بيكتب الاسم الحقيقي للمصدر.

## خطوط QCF (مجمع الملك فهد) لصفحات المصحف

| الملف | المصدر | الترخيص | التاريخ |
|---|---|---|---|
| `assets/fonts/QCF1.ttf` (صفحة ١ تجربة) | https://github.com/nuqayah/qpc-fonts — `mushaf-v1.5/page_1.ttf` (نسخة من خطوط مجمع الملك فهد) | خطوط المجمع: صدقة جارية، مجانية للاستخدام في تطبيق مجاني غير تجاري. الاستخدام التجاري يحتاج إذن كتابي | ٢ يناير ٢٠٢٧  **أُزيل من الشجرة**: كان ملف تجربة لصفحة ١ ومالوش قارئ في التطبيق؛ خط الصفحة الشغّال هو `assets/quran/qcf/p001.ttf`. |
| `assets/fonts/QCF4T_P1.ttf` (صفحة ١ تجربة) | QUL: https://qul.tarteel.ai/resources/font/qpc-v4-tajweed-font — نسخة woff2 من `@tlawat/mushaf-fonts-qpc-v4-tajweed@1.20260912.0` محوَّلة إلى TTF | Sadaqa-e-Jaria: مجاني في التطبيقات المجانية غير التجارية، والاستخدام التجاري بإذن كتابي | ٢ يناير ٢٠٢٧  **أُزيل من الشجرة**: كان ملف تجربة لصفحة ١ ومالوش قارئ في التطبيق؛ خط الصفحة الشغّال هو `assets/quran/qcf/p001.ttf`. |

- المجموعة الكاملة: ٦٠٤ صفحة. الأحجام المعلنة عند QUL: TTF ٦٨٫٧ ميجا،
  WOFF ٦٨٫٥ ميجا، WOFF2 ٥١٫٠ ميجا. مجموعة v1.5 عند nuqayah: ٥٨٫٧ ميجا.
- خطوط V4 الملوّنة فيها جداول COLR/CPAL: التجويد والأرقام والوردة كلهم جوه
  الخط نفسه، مش طبقة ألوان من عندنا.
- **نص الصفحة لازم يكون بترميز نفس الخط**: v1.5 بياخد `code_v1`، وV4 بياخد
  `code_v2`. لو اتدى الخط ترميز تاني بيرسم مربّعات فاضية. المصدر:
  https://api.qurancdn.com/api/qdc/verses/by_page/{page}?words=true&word_fields=code_v1,code_v2,v2_page,line_number
- فيه كمان عند QUL «KFGQPC V4 layout (1441H print)» — تخطيط بمواضع الكلمات
  للطبع نفسه، لو احتجنا الإحداثيات بدل ما نحسبها.
- الترخيص مش إطلاقًا: التطبيق لو اتنشر تجاريًا، الخطوط دي محتاجة إذن كتابي
  من صاحب الحق. لازم ده يتقال لسيد قبل النشر بأي شكل تجاري.
