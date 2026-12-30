package com.roaa.deen

import android.Manifest
import android.app.AlarmManager
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.OpenableColumns
import android.provider.Settings
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * القناة بين Dart والجانب الأصلي: جدول الأذان، إشعار العدّاد، وحالة
 * الإذونات (إشعارات / منبهات دقيقة / استثناء البطارية).
 */
class MainActivity : AudioServiceActivity() {
    private val channelName = "roaa/notifications"
    private var pendingPick: MethodChannel.Result? = null
    private var adhanChannel: MethodChannel? = null
    private var pendingAdhan: Map<String, String>? = null
    private val pickRequest = 4711

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        adhanChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
        adhanChannel!!.setMethodCallHandler { call, result ->
                when (call.method) {
                    "status" -> result.success(statusMap())
                    "pickLocalSound" -> {
                        pendingPick = result
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "audio/*"
                            addFlags(
                                Intent.FLAG_GRANT_READ_URI_PERMISSION or
                                    Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION
                            )
                        }
                        try {
                            startActivityForResult(intent, pickRequest)
                        } catch (_: Exception) {
                            pendingPick = null
                            result.success(null)
                        }
                    }
                    "takePendingAdhan" -> {
                        // لو التطبيق كان مقفول واتفتح من إشعار الأذان.
                        val pending = pendingAdhan
                        pendingAdhan = null
                        result.success(pending)
                    }
                    "muteSound" -> {
                        val muted = call.argument<Boolean>("muted") ?: false
                        AdhanPlaybackService.mute(this, muted)
                        result.success(null)
                    }
                    "checkLocalSound" -> {
                        val uri = call.argument<String>("uri") ?: ""
                        result.success(canRead(uri))
                    }
                    "syncAdhan" -> {
                        val enabled = call.argument<Boolean>("enabled") ?: false
                        val sound = call.argument<Boolean>("sound") ?: true
                        val asset = call.argument<String>("asset") ?: ""
                        val vibrate = call.argument<Boolean>("vibrate") ?: true
                        val assets = call.argument<Map<*, *>>("assets") ?: emptyMap<Any, Any>()
                        val alarms = call.argument<List<*>>("alarms") ?: emptyList<Any>()
                        AdhanScheduler.saveAndSchedule(
                            this, enabled, sound, vibrate, asset, assets, alarms
                        )
                        result.success(null)
                    }
                    "syncTasbihReminder" -> {
                        val enabled = call.argument<Boolean>("enabled") ?: false
                        val hour = call.argument<Number>("hour")?.toInt() ?: 8
                        val minute = call.argument<Number>("minute")?.toInt() ?: 0
                        TasbihReminder.saveAndSchedule(this, enabled, hour, minute)
                        result.success(null)
                    }
                    "showCountdown" -> {
                        val title = call.argument<String>("title") ?: ""
                        val text = call.argument<String>("text") ?: ""
                        val at = (call.argument<Number>("at") ?: 0).toLong()
                        RoaaNotifications.showCountdown(this, title, text, at)
                        result.success(null)
                    }
                    "hideCountdown" -> {
                        RoaaNotifications.hideCountdown(this)
                        result.success(null)
                    }
                    "requestNotifications" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
                            PackageManager.PERMISSION_GRANTED
                        ) {
                            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 1001)
                            result.success(false)
                        } else {
                            result.success(notificationsEnabled())
                        }
                    }
                    "openExactAlarmSettings" -> {
                        openExactAlarmSettings()
                        result.success(null)
                    }
                    "requestBatteryExemption" -> {
                        requestBatteryExemption()
                        result.success(null)
                    }
                    "previewSound" -> {
                        val asset = call.argument<String>("asset") ?: ""
                        if (asset.isNotEmpty()) {
                            AdhanPlaybackService.play(this, asset, "معاينة", preview = true)
                        }
                        result.success(null)
                    }
                    "stopSound" -> {
                        AdhanPlaybackService.stop(this)
                        result.success(null)
                    }
                    "updateWidget" -> {
                        val prayer = call.argument<String>("prayer") ?: ""
                        val remaining = call.argument<String>("remaining") ?: ""
                        RoaaWidgetProvider.save(this, prayer, remaining)
                        result.success(null)
                    }
                    "keepScreenOn" -> {
                        val on = call.argument<Boolean>("on") ?: false
                        if (on) {
                            window.addFlags(android.view.WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        } else {
                            window.clearFlags(android.view.WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        }
                        result.success(null)
                    }
                    "openNotificationSettings" -> {
                        openNotificationSettings()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun statusMap(): Map<String, Any> {
        val alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val exact = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            alarmManager.canScheduleExactAlarms()
        } else {
            true
        }
        val power = getSystemService(Context.POWER_SERVICE) as PowerManager
        return mapOf(
            "supported" to true,
            "notifications" to notificationsEnabled(),
            "exactAlarms" to exact,
            "battery" to power.isIgnoringBatteryOptimizations(packageName),
            "sdk" to Build.VERSION.SDK_INT,
        )
    }

    private fun notificationsEnabled(): Boolean {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        return manager.areNotificationsEnabled()
    }

    private fun openExactAlarmSettings() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return
        try {
            startActivity(
                Intent(
                    Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM,
                    Uri.parse("package:$packageName"),
                ),
            )
        } catch (_: Exception) {
            openAppDetails()
        }
    }

    private fun requestBatteryExemption() {
        val power = getSystemService(Context.POWER_SERVICE) as PowerManager
        if (power.isIgnoringBatteryOptimizations(packageName)) return
        try {
            startActivity(
                Intent(
                    Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                    Uri.parse("package:$packageName"),
                ),
            )
        } catch (_: Exception) {
            try {
                startActivity(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
            } catch (_: Exception) {
                openAppDetails()
            }
        }
    }

    private fun openNotificationSettings() {
        try {
            startActivity(
                Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                    .putExtra(Settings.EXTRA_APP_PACKAGE, packageName),
            )
        } catch (_: Exception) {
            openAppDetails()
        }
    }

    private fun openAppDetails() {
        try {
            startActivity(
                Intent(
                    Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                    Uri.parse("package:$packageName"),
                ),
            )
        } catch (_: Exception) {
        }
    }

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        captureAdhanIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        captureAdhanIntent(intent)
    }

    /** إشعار الأذان بيفتح نفس شاشة الأذان، سواء التطبيق كان شغّال أو مقفول. */
    private fun captureAdhanIntent(intent: Intent?) {
        if (intent?.getBooleanExtra("openAdhan", false) != true) return
        intent.removeExtra("openAdhan")
        val payload = mapOf(
            "prayer" to (intent.getStringExtra("prayer") ?: ""),
            "label" to (intent.getStringExtra("label") ?: ""),
        )
        val channel = adhanChannel
        if (channel == null) {
            pendingAdhan = payload
        } else {
            channel.invokeMethod("openAdhan", payload)
        }
    }

    /** بنحتفظ بإذن القراءة للـ URI بعد إعادة التشغيل، وبنختبر إنه لسه مقروء. */
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != pickRequest) return
        val pending = pendingPick
        pendingPick = null
        val uri = data?.data
        if (resultCode != RESULT_OK || uri == null) {
            pending?.success(null)
            return
        }
        try {
            contentResolver.takePersistableUriPermission(
                uri,
                Intent.FLAG_GRANT_READ_URI_PERMISSION,
            )
        } catch (_: Exception) {
            // بعض مزوّدي الملفات مش بيدّوا إذن دائم: بنكمل والاختبار هيقول.
        }
        pending?.success(
            mapOf(
                "uri" to uri.toString(),
                "label" to displayName(uri),
            )
        )
    }

    private fun displayName(uri: Uri): String {
        try {
            contentResolver.query(uri, null, null, null, null)?.use { cursor ->
                val index = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                if (index >= 0 && cursor.moveToFirst()) {
                    val name = cursor.getString(index)
                    if (!name.isNullOrBlank()) return name
                }
            }
        } catch (_: Exception) {
        }
        return uri.lastPathSegment ?: "ملف من الجهاز"
    }

    private fun canRead(value: String): Boolean {
        if (value.isEmpty()) return false
        return try {
            contentResolver.openFileDescriptor(Uri.parse(value), "r")?.use { true } ?: false
        } catch (_: Exception) {
            false
        }
    }
}
