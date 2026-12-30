package com.roaa.deen

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject

/**
 * جدول تنبيهات الأذان: بياخد المواقيت من Flutter (JSON) وبيحطّ لكل صلاة
 * منبّه دقيق (setExactAndAllowWhileIdle) بيفضل شغال في وضع Doze، وبيقرا
 * نفس الجدول تاني بعد إعادة تشغيل الموبايل.
 */
object AdhanScheduler {
    private const val PREFS = "roaa.notifications"
    private const val KEY_ALARMS = "alarms"
    private const val KEY_ENABLED = "enabled"
    private const val KEY_SOUND = "sound"
    private const val KEY_ASSET = "asset"
    private const val KEY_ASSETS = "assets_by_prayer"
    private const val KEY_VIBRATE = "vibrate"
    private const val MAX_ALARMS = 200
    private const val REQUEST_BASE = 100

    private fun prefs(context: Context) =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun isEnabled(context: Context): Boolean = prefs(context).getBoolean(KEY_ENABLED, false)

    fun soundEnabled(context: Context): Boolean = prefs(context).getBoolean(KEY_SOUND, true)

    fun vibrateEnabled(context: Context): Boolean = prefs(context).getBoolean(KEY_VIBRATE, true)

    /** مسار التسجيل المختار جوه الأصول، أو نص فاضي لو الاختيار نغمة الجهاز. */
    fun soundAsset(context: Context): String = prefs(context).getString(KEY_ASSET, "") ?: ""

    /**
     * تسجيل صلاة معيّنة: اختيارها الخاص لو موجود، وإلا الصوت الافتراضي.
     * ده اللي بيتشغّل وقت المنبّه، فكل صلاة بتقدر يكون ليها صوت مختلف.
     */
    fun assetFor(context: Context, prayer: String): String {
        val raw = prefs(context).getString(KEY_ASSETS, "") ?: ""
        if (raw.isNotEmpty()) {
            try {
                val obj = JSONObject(raw)
                if (obj.has(prayer)) return obj.optString(prayer, "")
            } catch (_: Exception) {
                // نص تالف: نرجع للافتراضي بدل ما نقع.
            }
        }
        return soundAsset(context)
    }

    fun alarmsJson(context: Context): String =
        prefs(context).getString(KEY_ALARMS, "[]") ?: "[]"

    /** يستقبل الجدول من Flutter ويحفظه ويجدوله من أول وجديد. */
    fun saveAndSchedule(
        context: Context,
        enabled: Boolean,
        sound: Boolean,
        vibrate: Boolean,
        asset: String,
        assets: Map<*, *>,
        alarms: List<*>,
    ) {
        val array = JSONArray()
        for (item in alarms) {
            val map = item as? Map<*, *> ?: continue
            val obj = JSONObject()
            obj.put("prayer", map["prayer"]?.toString() ?: "")
            obj.put("label", map["label"]?.toString() ?: "")
            obj.put("at", (map["at"] as? Number)?.toLong() ?: 0L)
            obj.put("early", (map["early"] as? Boolean) ?: false)
            obj.put("minutes", (map["minutes"] as? Number)?.toInt() ?: 0)
            array.put(obj)
        }
        val assetsJson = JSONObject()
        for ((key, value) in assets) {
            val prayer = key?.toString() ?: continue
            assetsJson.put(prayer, value?.toString() ?: "")
        }
        prefs(context).edit()
            .putBoolean(KEY_ENABLED, enabled)
            .putBoolean(KEY_SOUND, sound)
            .putBoolean(KEY_VIBRATE, vibrate)
            .putString(KEY_ASSET, asset)
            .putString(KEY_ASSETS, assetsJson.toString())
            .putString(KEY_ALARMS, array.toString())
            .apply()
        RoaaNotifications.ensureChannels(context, sound, vibrate)
        schedule(context)
    }

    /** يلغي المنبهات القديمة ويحطّ اللي لسه جاي من الجدول المحفوظ. */
    fun schedule(context: Context) {
        val manager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        for (i in 0 until MAX_ALARMS) {
            manager.cancel(pendingIntent(context, i, null))
        }
        if (!isEnabled(context)) return

        val now = System.currentTimeMillis()
        val array = JSONArray(alarmsJson(context))
        var index = 0
        for (i in 0 until array.length()) {
            if (index >= MAX_ALARMS) break
            val obj = array.optJSONObject(i) ?: continue
            val at = obj.optLong("at")
            if (at <= now + 2000L) continue
            val intent = pendingIntent(context, index, obj)
            if (exactAllowed(manager)) {
                manager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, intent)
            } else {
                // لو المستخدم مش مسامح بالمنبهات الدقيقة، بنستخدم أقرب بديل
                // والنظام ممكن يأخّره — والواجهة بتقول له ده.
                manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, intent)
            }
            index++
        }
    }

    private fun exactAllowed(manager: AlarmManager): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.S || manager.canScheduleExactAlarms()

    private fun pendingIntent(context: Context, requestCode: Int, obj: JSONObject?): PendingIntent {
        val intent = Intent(context, AdhanReceiver::class.java)
        if (obj != null) {
            intent.putExtra("prayer", obj.optString("prayer"))
            intent.putExtra("label", obj.optString("label"))
            intent.putExtra("at", obj.optLong("at"))
            intent.putExtra("early", obj.optBoolean("early"))
            intent.putExtra("minutes", obj.optInt("minutes"))
            intent.putExtra("kind", obj.optString("kind"))
        }
        return PendingIntent.getBroadcast(
            context,
            REQUEST_BASE + requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }
}
