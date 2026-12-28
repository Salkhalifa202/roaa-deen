# رُؤى — تطبيق أندرويد

مسبحة وأذكار ومواقيت الصلاة، بهوية ROAA الذهبية. Flutter 3.50.4 · Dart 3.14.4 · Android SDK 35/36 · JDK 17.

## البنية

```
lib/
  core/       brand (الهوية والألوان ورابط القناة) · strings · storage · settings_controller · tasbih_state
  theme/      app_theme (فاتح/داكن، خط Cairo للواجهة وAmiri للنصوص)
  data/       models · adhkar_repository (يقرأ assets/data/adhkar_sample.json)
  widgets/    brand_mark
  features/   home · tasbih · adhkar · prayer · quran · qibla · settings
assets/
  data/       adhkar_sample.json (عينة — تُستبدل بالملف الكامل بنفس الشكل)
  branding/   roaa_mark.png · roaa_icon_512.png
  fonts/      Cairo (4 أوزان) · Amiri · AmiriQuran
test/
  golden_screens_test.dart · goldens/*.png
```

## البناء

انظر `BUILD.md` للخطوات الكاملة محليًا، و`GITHUB.md` للبناء على GitHub Actions.

## الأيقونة

مبنية من ماستر المستخدم (2048×2048، خلفية سوداء) — لا تكبير من مصدر صغير:

- **Adaptive icon**: كانفس 108dp، والمعيّن بعرض **60/108** (0.5556) — أي 240px على 432px — ليبقى داخل دائرة الأمان 66dp ولا يُقصّ مع أي قناع (دائرة أو squircle أو مربع).
- **الأيقونات التقليدية**: 48 / 72 / 96 / 144 / 192 px، المعيّن بعرض 0.72 من المقاس.
- **طبقة monochrome** لثيمات Android 13 (أيقونات النظام الملوّنة).
- **أيقونة Play**: 512×512 في `assets/branding/roaa_icon_512.png`.
- الخلفية `#0A0A0A`، والمفتاح يبني الشفافية من اللون مع إزالة دمج الحواف من الخلفية السوداء، ثم تصغير واحد بـ LANCZOS من الماستر إلى كل مقاس.

## ملاحظة على اختبارات الـ golden

`flutter_tester` بيرسم الحركات (التشكيل) في النص العربي مفكوكة عن الحروف — ده عيب في هارنس الاختبار نفسه، **مش** في الخط ولا في التطبيق. على جهاز أندرويد حقيقي التشكيل صحيح، واتأكد من صاحب المشروع على جهازه. متبنِش أي قرار على شكل التشكيل في صور الـ golden؛ الصور مفيدة للتخطيط والألوان والمقاسات فقط.

## المحتوى

نصوص الأذكار في العينة من «حصن المسلم»، ومعلّمة في الواجهة كعينة، ومحتاجة مطابقة نهائية على النسخة المطبوعة قبل النشر. ملف المستخدم الكامل بنفس شكل `adhkar_sample.json` يستبدلها بالكامل.
