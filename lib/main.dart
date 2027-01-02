import 'package:just_audio_background/just_audio_background.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter/services.dart';

import 'app.dart';
import 'features/quran/mushaf_ready_page.dart';
import 'core/settings_controller.dart';
import 'core/hijri_offset.dart';
import 'core/storage.dart';
import 'core/tasbih_state.dart';
import 'features/prayer/adhan_controller.dart';
import 'features/quran/mushaf_page_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppStorage.init();
  SettingsController.instance.load();
  TasbihState.load();
  // تصحيح التاريخ الهجري لازم يكون محمّل قبل أول إطار، وإلا اليوم بيظهر
  // بالتصحيح القديم لحظة ثم يقفز.
  await HijriOffset.load();
  // تشغيل التلاوة في الخلفية: قناة الإشعار اللي بتظهر مع المشغّل.
  // لو الإعداد فشل التطبيق بيفضل شغّال، والتلاوة بتشتغل في المقدمة بس.
  try {
    await JustAudioBackground.init(
      androidNotificationChannelId: 'com.roaa.deen.channel.audio',
      androidNotificationChannelName: 'تشغيل التلاوة',
      androidNotificationOngoing: true,
    );
  } catch (_) {}

  // عدد صفحات المصحف المتنزّلة: بيتقرا مرة واحدة عند البدء عشان شاشة
  // المصحف تعرف تعرض «نزّل الصفحات» ولا لأ من غير انتظار.
  await MushafPageCrop.load(rootBundle);
  await MushafPageStore.init();

  // جدول التنبيهات بيتسلّم للجانب الأصلي قبل ما الواجهة تظهر.
  await AdhanController.sync();
  runApp(const DeenApp());
}
