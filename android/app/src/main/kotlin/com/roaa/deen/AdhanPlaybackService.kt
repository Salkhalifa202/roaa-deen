package com.roaa.deen

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.os.Build
import android.os.IBinder

/**
 * تشغيل الأذان كامل في الخلفية.
 *
 * صوت إشعار أندرويد مش بيشيل أذان تلات دقايق: النظام ممكن يقطعه، وDoze
 * مش بيحترمه. فالتشغيل هنا في Service في المقدمة بـMediaPlayer وaudio
 * focus، والمنبّه الدقيق هو اللي بيبدأه، والإشعار فيه زرار إيقاف.
 */
class AdhanPlaybackService : Service() {
    companion object {
        const val ACTION_PLAY = "com.roaa.deen.adhan.PLAY"
        const val ACTION_PREVIEW = "com.roaa.deen.adhan.PREVIEW"
        const val ACTION_STOP = "com.roaa.deen.adhan.STOP"
        const val EXTRA_ASSET = "asset"
        const val ACTION_MUTE = "com.roaa.deen.action.MUTE"
        const val EXTRA_MUTED = "muted"
        const val EXTRA_LABEL = "label"
        const val EXTRA_PREVIEW = "preview"

        private const val CHANNEL = "roaa_adhan_playback"
        private const val NOTIFICATION_ID = 2101

        /** كتم الصوت أو إرجاعه من غير ما التشغيل نفسه يقف. */
        fun mute(context: Context, muted: Boolean) {
            val intent = Intent(context, AdhanPlaybackService::class.java).apply {
                action = ACTION_MUTE
                putExtra(EXTRA_MUTED, muted)
            }
            try {
                context.startService(intent)
            } catch (_: Exception) {
            }
        }

        fun play(context: Context, asset: String, label: String, preview: Boolean = false) {
            val intent = Intent(context, AdhanPlaybackService::class.java).apply {
                action = if (preview) ACTION_PREVIEW else ACTION_PLAY
                putExtra(EXTRA_ASSET, asset)
                putExtra(EXTRA_LABEL, label)
                putExtra(EXTRA_PREVIEW, preview)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
        }

        fun stop(context: Context) {
            val intent = Intent(context, AdhanPlaybackService::class.java).apply {
                action = ACTION_STOP
            }
            try {
                context.startService(intent)
            } catch (_: Exception) {
            }
        }
    }

    private var player: MediaPlayer? = null
    private var focusRequest: AudioFocusRequest? = null
    private lateinit var audioManager: AudioManager

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        audioManager = getSystemService(Context.AUDIO_SERVICE) as AudioManager
        ensureChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_MUTE) {
            val muted = intent.getBooleanExtra(EXTRA_MUTED, false)
            player?.setVolume(if (muted) 0f else 1f, if (muted) 0f else 1f)
            return START_NOT_STICKY
        }
        if (intent == null || intent.action == ACTION_STOP) {
            finishPlayback()
            return START_NOT_STICKY
        }
        val asset = intent.getStringExtra(EXTRA_ASSET) ?: return finishAndStop()
        val label = intent.getStringExtra(EXTRA_LABEL) ?: "الصلاة"
        val preview = intent.getBooleanExtra(EXTRA_PREVIEW, false)

        startForegroundCompat(label, preview)
        playAsset(asset, label, preview)
        return START_NOT_STICKY
    }

    private fun startForegroundCompat(label: String, preview: Boolean) {
        val notification = buildNotification(label, preview)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(
                NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK,
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
    }

    private fun playAsset(asset: String, label: String, preview: Boolean) {
        releasePlayer()
        val attributes = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_ALARM)
            .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
            .build()
        requestFocus(attributes)
        try {
            player = MediaPlayer().apply {
                setAudioAttributes(attributes)
                if (asset.startsWith("content://") || asset.startsWith("file://")) {
                    // ملف اختاره المستخدم من جهازه: بنقراه بالـ URI المصرّح بيه.
                    setDataSource(this@AdhanPlaybackService, android.net.Uri.parse(asset))
                } else {
                    val descriptor = assets.openFd("flutter_assets/$asset")
                    setDataSource(descriptor.fileDescriptor, descriptor.startOffset, descriptor.length)
                    descriptor.close()
                }
                setOnCompletionListener { finishPlayback() }
                setOnErrorListener { _, _, _ ->
                    finishPlayback()
                    true
                }
                prepare()
                start()
            }
            if (preview) {
                // المعاينة بتقف لوحدها بعد 20 ثانية.
                android.os.Handler(mainLooper).postDelayed({
                    if (player != null) finishPlayback()
                }, 20_000L)
            }
        } catch (_: Exception) {
            // الملف مش موجود أو مش مقروء: بنقفل بهدوء بدل ما نسيب إشعار معلّق.
            finishPlayback()
        }
    }

    private fun requestFocus(attributes: AudioAttributes) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val request = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
                .setAudioAttributes(attributes)
                .setOnAudioFocusChangeListener { }
                .build()
            focusRequest = request
            audioManager.requestAudioFocus(request)
        } else {
            @Suppress("DEPRECATION")
            audioManager.requestAudioFocus(
                null,
                AudioManager.STREAM_ALARM,
                AudioManager.AUDIOFOCUS_GAIN_TRANSIENT,
            )
        }
    }

    private fun abandonFocus() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            focusRequest?.let { audioManager.abandonAudioFocusRequest(it) }
            focusRequest = null
        } else {
            @Suppress("DEPRECATION")
            audioManager.abandonAudioFocus(null)
        }
    }

    private fun releasePlayer() {
        player?.let {
            try {
                if (it.isPlaying) it.stop()
            } catch (_: Exception) {
            }
            it.release()
        }
        player = null
    }

    private fun finishPlayback() {
        releasePlayer()
        abandonFocus()
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    private fun finishAndStop(): Int {
        finishPlayback()
        return START_NOT_STICKY
    }

    override fun onDestroy() {
        releasePlayer()
        abandonFocus()
        super.onDestroy()
    }

    private fun ensureChannel() {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (manager.getNotificationChannel(CHANNEL) == null) {
            val channel = NotificationChannel(
                CHANNEL,
                "تشغيل الأذان",
                NotificationManager.IMPORTANCE_LOW,
            )
            channel.setSound(null, null)
            channel.setShowBadge(false)
            channel.enableVibration(false)
            manager.createNotificationChannel(channel)
        }
    }

    private fun buildNotification(label: String, preview: Boolean): Notification {
        val stopIntent = Intent(this, AdhanPlaybackService::class.java).apply {
            action = ACTION_STOP
        }
        val stopPending = PendingIntent.getService(
            this,
            2,
            stopIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val openIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra("openAdhan", true)
            putExtra("label", label)
        }
        val openPending = PendingIntent.getActivity(
            this,
            1,
            openIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val title = if (preview) "معاينة الصوت" else "الأذان · $label"
        return Notification.Builder(this, CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_adhan)
            .setContentTitle(title)
            .setContentText(if (preview) "بيتعرض مقطع قصير" else "بيشتغل الآن")
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setCategory(Notification.CATEGORY_TRANSPORT)
            .setContentIntent(openPending)
            .addAction(
                Notification.Action.Builder(null, "إيقاف", stopPending).build(),
            )
            .build()
    }
}
