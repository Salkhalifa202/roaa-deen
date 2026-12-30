package com.roaa.deen

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * بعد إعادة تشغيل الموبايل (أو تغيير الوقت/المنطقة الزمنية) المنبهات
 * بتتمسح، فبنجدولها تاني من الجدول المحفوظ.
 */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        AdhanScheduler.schedule(context)
        TasbihReminder.schedule(context)
    }
}
