package com.roaa.deen

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** بيشتغل وقت المنبّه نفسه: بينزّل إشعار الأذان وبيجدول اللي بعده. */
class AdhanReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val label = intent.getStringExtra("label") ?: "الصلاة"
        val prayer = intent.getStringExtra("prayer") ?: ""
        val at = intent.getLongExtra("at", System.currentTimeMillis())
        if (intent.getStringExtra("kind") == "tasbih") {
            // تذكير المسبحة: إشعار هادي، وبنجدول تذكير بكره.
            RoaaNotifications.showTasbih(context, TasbihReminder.TITLE, TasbihReminder.TEXT)
            TasbihReminder.schedule(context)
            return
        }
        if (intent.getStringExtra("kind") == "qiyam") {
            // منبّه الثلث الأخير: إشعار هادي، مش أذان.
            RoaaNotifications.showQiyam(context, label)
            AdhanScheduler.schedule(context)
            return
        }
        if (intent.getBooleanExtra("early", false)) {
            // تنبيه مبكر: إشعار تاني بقناته وصوته ونصه، مش الأذان بدري.
            RoaaNotifications.showEarly(context, label, intent.getIntExtra("minutes", 10))
            AdhanScheduler.schedule(context)
            return
        }
        // صوت الصلاة دي تحديدًا، وإلا الافتراضي.
        val asset = AdhanScheduler.assetFor(context, prayer)
        if (AdhanScheduler.soundEnabled(context) && asset.isNotEmpty()) {
            // تسجيل كامل: بيتشغّل في Service في المقدمة، مش صوت إشعار.
            AdhanPlaybackService.play(context, asset, label)
        } else {
            RoaaNotifications.showAdhan(context, label, prayer, at)
        }
        AdhanScheduler.schedule(context)
    }
}
