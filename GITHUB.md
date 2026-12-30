# رفع المشروع على GitHub وبناء الـ APK من Actions

المستودع **خاص (Private)** — الكود بتاع «رُؤى» مِلك صاحب المشروع.

## 1) إنشاء المستودع الخاص والرفع (مرة واحدة، من جهاز فيه git)
```bash
cd roaa_deen
git init
git add .
git commit -m "رُؤى — النسخة الأولى (هيكل + رئيسية + مسبحة + أذكار + مواقيت)"
git branch -M main
# بعد ما تنشئ المستودع الفاضي من github.com/new (اختار Private):
git remote add origin https://github.com/<USERNAME>/roaa-deen.git
git push -u origin main
```

## 2) البناء على GitHub Actions
- المستودع → تبويب **Actions** → `build-android` → **Run workflow**.
- بعد ما يخلص، حمّل من قسم **Artifacts**:
  - `roaa-deen-apk` → `app-release.apk` (للتجربة على الموبايل مباشرة)
  - `roaa-deen-aab` → `app-release.aab` (للرفع على Google Play)

## 3) ملاحظات
- الـ workflow يستخدم Flutter **3.50.4** و JDK **17** — نفس النسخة اللي المشروع اتبنى عليها.
- نسخة الإصدار دي موقّعة بمفتاح الـ debug، فبتنفع للتجربة بس. للنشر على Play اتبع قسم التوقيع في `BUILD.md`.
- أي push على `main` بيبني تلقائيًا، وكمان تقدر تشغّله يدوي في أي وقت.
