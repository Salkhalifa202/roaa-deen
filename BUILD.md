# بناء «رُؤى» على جهاز عادي

النسخة اللي المشروع اتبنى عليها: **Flutter 3.50.4 (stable) · Dart 3.14.4 · JDK 17 · Android SDK 35 (build-tools 36.0.0)**.

## 1) الأدوات المطلوبة
- Flutter SDK 3.50.4: https://docs.flutter.dev/get-started/install
- JDK 17 (Temurin) — لازم 17، مش 11.
- Android SDK: من Android Studio، أو `sdkmanager "platform-tools" "platforms;android-35" "build-tools;36.0.0"`.
- بعد التثبيت: `flutter doctor --android-licenses` ثم `flutter doctor` لازم كل حاجة تطلع ✓.

## 2) بناء نسخة تجريبية بسرعة (أسرع طريقة تشوف التطبيق)
```bash
flutter pub get
flutter build apk --debug
```
الملف: `build/app/outputs/flutter-apk/app-debug.apk`

## 3) بناء نسخة الإصدار (Release)
```bash
flutter build apk --release      # APK للتجربة المباشرة
flutter build appbundle --release # AAB لمتجر Play
```
- APK: `build/app/outputs/flutter-apk/app-release.apk`
- AAB: `build/app/outputs/bundle/release/app-release.aab`

## 4) التوقيع (مطلوب للنشر على Play، ومش مطلوب للتجربة)
من غير توقيع، Flutter بيوقّع نسخة الإصدار بمفتاح الـ debug، وده كويس للتجربة بس **مرفوض** في المتجر.

توليد مفتاح جديد:
```bash
keytool -genkey -v -keystore ~/roaa-deen-upload.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```
ينشئ ملف `roaa-deen-upload.jks` — **خزّنه في مكان آمن ومتشيلوش من المشروع بأي شكل**؛ لو ضاع مش هتقدر تحدّث التطبيق على Play تاني.

أنشئ `android/key.properties` (لا يُرفع على git):
```properties
storePassword=كلمة_سر_المخزن
keyPassword=كلمة_سر_المفتاح
keyAlias=upload
storeFile=/المسار/الكامل/roaa-deen-upload.jks
```
وبعدين في `android/app/build.gradle.kts` بدّل بلوك `release`:
```kotlin
import java.util.Properties
import java.io.FileInputStream

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = file(keystoreProperties["storeFile"] as String)
            storePassword = keystoreProperties["storePassword"] as String
        }
    }
    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}
```
(الأسهل: خلي GitHub Actions يبني الـ AAB غير الموقّع، وترفع على Play من Play Console مع مفتاح التوقيع بتاعك، أو تستخدم Play App Signing.)

## 5) بناء على GitHub بدون أي تثبيت محلي
الملف `.github/workflows/build.yml` جاهز في المستودع. بعد رفع الكود:
1. GitHub → Actions → `build-android` → Run workflow.
2. في آخر التشغيل هتلاقي `roaa-deen-apk` و `roaa-deen-aab` جاهزين للتحميل.

## 6) الملفات المهمة
- `lib/core/brand.dart` — الاسم، الـ package id، رابط القناة، وألوان الهوية.
- `lib/theme/app_theme.dart` — الوضع الفاتح والداكن وخط Cairo.
- `assets/data/adhkar_sample.json` — عينة الأذكار؛ ملف المستخدم الكامل بنفس الشكل يستبدلها بالكامل.
- `assets/branding/roaa_mark.png` — العلامة (مقصوصة من صورته، بخلفية شفافة).
