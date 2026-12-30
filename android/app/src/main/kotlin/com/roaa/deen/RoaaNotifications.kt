package com.roaa.deen

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.RingtoneManager

/**
 * قنوات التنبيه وإشعاراته.
 *
 * قناة الأذان: أهمية عالية، صوتها من نغمة المنبه في الجهاز على مسار
 * صوت المنبّه (مش صوت الوسائط)، فبتفضل مسموعة حتى لو الوسائط واطية.
 * قناة العدّاد: أهمية منخفضة وصامتة، والعدّاد بيتحرّك من النظام نفسه
 * (chronometer) من غير ما التطبيق يصحى كل ثانية.
 */
object RoaaNotifications {
    const val CHANNEL_ADHAN = "roaa_adhan"
    const val CHANNEL_COUNTDOWN = "roaa_countdown"
    const val CHANNEL_EARLY = "roaa_early"
    const val CHANNEL_TASBIH = "roaa_tasbih"

    private const val ID_ADHAN = 2001
    private const val ID_COUNTDOWN = 1001
    private const val ID_EARLY = 2002
    private const val ID_TASBIH = 2003
    private const val KEY_CHANNEL_SOUND = "channelSound"
    private const val KEY_CHANNEL_VIBRATE = "channelVibrate"

    fun ensureChannels(context: Context, sound: Boolean, vibrate: Boolean = true) {
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val prefs = context.getSharedPreferences("roaa.notifications", Context.MODE_PRIVATE)
        val previousSound = prefs.getBoolean(KEY_CHANNEL_SOUND, true)
        val previousVibrate = prefs.getBoolean(KEY_CHANNEL_VIBRATE, true)

        // صوت القناة ما بيتغيّرش بعد إنشائها، فبنعيد إنشاءها لو الإعداد اتغيّر.
        if (manager.getNotificationChannel(CHANNEL_ADHAN) == null ||
            previousSound != sound || previousVibrate != vibrate
        ) {
            manager.deleteNotificationChannel(CHANNEL_ADHAN)
            val channel = NotificationChannel(
                CHANNEL_ADHAN,
                "الأذان",
                NotificationManager.IMPORTANCE_HIGH,
            )
            channel.description = "تنبيه وقت كل صلاة"
            channel.lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            if (sound) {
                val uri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
                    ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
                val attributes = AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ALARM)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build()
                channel.setSound(uri, attributes)
                channel.enableVibration(true)
                channel.vibrationPattern = longArrayOf(0, 700, 400, 700)
            } else {
                channel.setSound(null, null)
                channel.enableVibration(false)
            }
            manager.createNotificationChannel(channel)
            prefs.edit()
                .putBoolean(KEY_CHANNEL_SOUND, sound)
                .putBoolean(KEY_CHANNEL_VIBRATE, vibrate)
                .apply()
        }

        // قناة التنبيه المبكر: صوتها نغمة إشعار قصيرة، مش تسجيل الأذان.
        if (manager.getNotificationChannel(CHANNEL_EARLY) == null) {
            val early = NotificationChannel(
                CHANNEL_EARLY,
                "تنبيه قبل الأذان",
                NotificationManager.IMPORTANCE_HIGH,
            )
            early.description = "تنبيه قصير قبل الأذان بخمس أو عشر أو ربع ساعة"
            early.lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            manager.createNotificationChannel(early)
        }

        if (manager.getNotificationChannel(CHANNEL_COUNTDOWN) == null) {
            val countdown = NotificationChannel(
                CHANNEL_COUNTDOWN,
                "عدّاد الصلاة القادمة",
                NotificationManager.IMPORTANCE_LOW,
            )
            countdown.setShowBadge(false)
            countdown.setSound(null, null)
            countdown.enableVibration(false)
            manager.createNotificationChannel(countdown)
        }

        // تذكير المسبحة: قناة هادية، إشعار واحد في اليوم.
        if (manager.getNotificationChannel(CHANNEL_TASBIH) == null) {
            val tasbih = NotificationChannel(
                CHANNEL_TASBIH,
                "تذكير المسبحة",
                NotificationManager.IMPORTANCE_DEFAULT,
            )
            tasbih.setShowBadge(true)
            manager.createNotificationChannel(tasbih)
        }
    }

    /** إشعار تذكير المسبحة: عنوان ونص قصير، من غير صوت أذان. */
    fun showTasbih(context: Context, title: String, text: String) {
        ensureChannels(
            context,
            AdhanScheduler.soundEnabled(context),
            AdhanScheduler.vibrateEnabled(context),
        )
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val notification = Notification.Builder(context, CHANNEL_TASBIH)
            .setSmallIcon(R.drawable.ic_stat_adhan)
            .setContentTitle(title)
            .setContentText(text)
            .setStyle(Notification.BigTextStyle().bigText(text))
            .setAutoCancel(true)
            .setCategory(Notification.CATEGORY_REMINDER)
            .setContentIntent(contentIntent(context))
            .build()
        try {
            manager.notify(ID_TASBIH, notification)
        } catch (_: SecurityException) {
        }
    }

    fun showAdhan(context: Context, label: String, prayer: String, atMillis: Long) {
        ensureChannels(
            context,
            AdhanScheduler.soundEnabled(context),
            AdhanScheduler.vibrateEnabled(context),
        )
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val body = "حان الآن وقت صلاة $label"
        val notification = Notification.Builder(context, CHANNEL_ADHAN)
            .setSmallIcon(R.drawable.ic_stat_adhan)
            .setContentTitle("الأذان · $label")
            .setContentText(body)
            .setStyle(Notification.BigTextStyle().bigText(body))
            .setCategory(Notification.CATEGORY_ALARM)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setAutoCancel(true)
            .setWhen(atMillis)
            .setShowWhen(true)
            .setContentIntent(contentIntent(context, prayer, label))
            .build()
        try {
            manager.notify(ID_ADHAN, notification)
        } catch (_: SecurityException) {
            // الإشعارات مرفوضة من النظام — الواجهة بتعرض الحالة.
        }
    }

    /** تنبيه مبكر: إشعار مستقل بقناته وصوته، والنص بيقول فاضل قد إيه. */
    /** منبّه الثلث الأخير: قناة التذكيرات، من غير صوت أذان. */
    fun showQiyam(context: Context, label: String) {
        ensureChannels(
            context,
            AdhanScheduler.soundEnabled(context),
            AdhanScheduler.vibrateEnabled(context),
        )
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val body = "قام الليل: بدأ الثلث الأخير. قم فصلِّ ما تيسّر."
        val notification = Notification.Builder(context, CHANNEL_EARLY)
            .setSmallIcon(R.drawable.ic_stat_adhan)
            .setContentTitle(label)
            .setContentText(body)
            .setStyle(Notification.BigTextStyle().bigText(body))
            .setCategory(Notification.CATEGORY_REMINDER)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setAutoCancel(true)
            .build()
        manager.notify(ID_EARLY + 77, notification)
    }

    fun showEarly(context: Context, label: String, minutes: Int) {
        ensureChannels(
            context,
            AdhanScheduler.soundEnabled(context),
            AdhanScheduler.vibrateEnabled(context),
        )
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val left = when (minutes) {
            15 -> "ربع ساعة"
            10 -> "عشر دقايق"
            5 -> "خمس دقايق"
            else -> "$minutes دقيقة"
        }
        val body = "فاضل $left على أذان $label"
        val notification = Notification.Builder(context, CHANNEL_EARLY)
            .setSmallIcon(R.drawable.ic_stat_adhan)
            .setContentTitle("قبل الأذان · $label")
            .setContentText(body)
            .setStyle(Notification.BigTextStyle().bigText(body))
            .setCategory(Notification.CATEGORY_REMINDER)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setAutoCancel(true)
            .build()
        manager.notify(ID_EARLY + label.hashCode() % 100, notification)
    }

    fun showCountdown(context: Context, title: String, text: String, atMillis: Long) {
        ensureChannels(
            context,
            AdhanScheduler.soundEnabled(context),
            AdhanScheduler.vibrateEnabled(context),
        )
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val notification = Notification.Builder(context, CHANNEL_COUNTDOWN)
            .setSmallIcon(R.drawable.ic_stat_adhan)
            .setContentTitle(title)
            .setContentText(text)
            .setWhen(atMillis)
            .setShowWhen(true)
            .setUsesChronometer(true)
            .setChronometerCountDown(true)
            .setOnlyAlertOnce(true)
            .setOngoing(true)
            .setCategory(Notification.CATEGORY_PROGRESS)
            .setContentIntent(contentIntent(context))
            .build()
        try {
            manager.notify(ID_COUNTDOWN, notification)
        } catch (_: SecurityException) {
        }
    }

    fun hideCountdown(context: Context) {
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.cancel(ID_COUNTDOWN)
    }

    private fun contentIntent(
        context: Context,
        prayer: String = "",
        label: String = "",
    ): PendingIntent {
        val intent = Intent(context, MainActivity::class.java)
        intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        intent.putExtra("openAdhan", true)
        intent.putExtra("prayer", prayer)
        intent.putExtra("label", label)
        return PendingIntent.getActivity(
            context,
            1,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }
}
