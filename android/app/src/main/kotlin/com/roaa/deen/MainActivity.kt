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

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "status" -> result.success(statusMap())
                    "syncAdhan" -> {
                        val enabled = call.argument<Boolean>("enabled") ?: false
                        val sound = call.argument<Boolean>("sound") ?: true
                        val asset = call.argument<String>("asset") ?: ""
                        val assets = call.argument<Map<*, *>>("assets") ?: emptyMap<Any, Any>()
                        val alarms = call.argument<List<*>>("alarms") ?: emptyList<Any>()
                        AdhanScheduler.saveAndSchedule(
                            this, enabled, sound, asset, assets, alarms
                        )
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
}
