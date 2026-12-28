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
        RoaaNotifications.showAdhan(context, label, prayer, at)
        AdhanScheduler.schedule(context)
    }
}
