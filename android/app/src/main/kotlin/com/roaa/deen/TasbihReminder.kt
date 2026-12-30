package com.roaa.deen

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import java.util.Calendar

/**
 * تذكير المسبحة اليومي: إشعار واحد كل يوم في الوقت اللي المستخدم اختاره.
 * منبّه دقيق لو النظام سامح، وإلا أقرب بديل ممكن — زي تنبيهات الأذان.
 * المعرّف بعيد عن مدى AdhanScheduler (100..300) عشان جدول الأذان ما يمسحهوش.
 */
object TasbihReminder {
    const val TITLE = "المسبحة"
    const val TEXT = "حان وقت أذكارك — سبّح دقيقة تهدأ بها."

    private const val PREFS = "roaa.notifications"
    private const val KEY_ENABLED = "tasbihReminderEnabled"
    private const val KEY_HOUR = "tasbihReminderHour"
    private const val KEY_MINUTE = "tasbihReminderMinute"
    private const val REQUEST = 901

    private fun prefs(context: Context) =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun isEnabled(context: Context): Boolean = prefs(context).getBoolean(KEY_ENABLED, false)

    fun saveAndSchedule(context: Context, enabled: Boolean, hour: Int, minute: Int) {
        prefs(context).edit()
            .putBoolean(KEY_ENABLED, enabled)
            .putInt(KEY_HOUR, hour)
            .putInt(KEY_MINUTE, minute)
            .apply()
        if (enabled) schedule(context) else cancel(context)
    }

    /** يجدول التذكير الجاي: النهارده لو الوقت لسه جاي، وإلا بكره. */
    fun schedule(context: Context) {
        val manager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        manager.cancel(pendingIntent(context))
        if (!isEnabled(context)) return

        val p = prefs(context)
        val hour = p.getInt(KEY_HOUR, 8)
        val minute = p.getInt(KEY_MINUTE, 0)
        val now = Calendar.getInstance()
        val next = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, hour)
            set(Calendar.MINUTE, minute)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
            if (before(now)) add(Calendar.DAY_OF_YEAR, 1)
        }
        val at = next.timeInMillis
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !manager.canScheduleExactAlarms()) {
            manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pendingIntent(context))
        } else {
            manager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pendingIntent(context))
        }
    }

    fun cancel(context: Context) {
        val manager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        manager.cancel(pendingIntent(context))
    }

    private fun pendingIntent(context: Context): PendingIntent {
        val intent = Intent(context, AdhanReceiver::class.java)
        intent.putExtra("kind", "tasbih")
        return PendingIntent.getBroadcast(
            context,
            REQUEST,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }
}
