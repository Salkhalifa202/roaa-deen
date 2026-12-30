package com.roaa.deen

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

/**
 * ودجت الرئيسية: اسم الصلاة القادمة والوقت الباقي.
 *
 * القيم بتيجي من التطبيق نفسه عبر [save] وقت ما المواقيت بتتحدّث، والودجت
 * بيقراها من التخزين — فمفيش حساب مواقيت في الجانب الأصلي ومفيش مصدرين
 * للحقيقة. لو مفيش قيم محفوظة، الودجت بيعرض دعوة لفتح التطبيق.
 */
class RoaaWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (id in appWidgetIds) {
            appWidgetManager.updateAppWidget(id, views(context))
        }
    }

    companion object {
        private const val PREFS = "roaa_widget"
        private const val KEY_PRAYER = "prayer"
        private const val KEY_REMAINING = "remaining"

        fun save(context: Context, prayer: String, remaining: String) {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                .edit()
                .putString(KEY_PRAYER, prayer)
                .putString(KEY_REMAINING, remaining)
                .apply()
            refresh(context)
        }

        fun refresh(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, RoaaWidgetProvider::class.java))
            for (id in ids) {
                manager.updateAppWidget(id, views(context))
            }
        }

        private fun views(context: Context): RemoteViews {
            val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            val prayer = prefs.getString(KEY_PRAYER, "") ?: ""
            val remaining = prefs.getString(KEY_REMAINING, "") ?: ""
            val views = RemoteViews(context.packageName, R.layout.roaa_widget)
            views.setTextViewText(
                R.id.widget_prayer,
                if (prayer.isEmpty()) "افتح رُؤى" else prayer,
            )
            views.setTextViewText(
                R.id.widget_remaining,
                if (remaining.isEmpty()) "لعرض المواقيت" else remaining,
            )
            val open = Intent(context, MainActivity::class.java)
            val pending = PendingIntent.getActivity(
                context,
                0,
                open,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            views.setOnClickPendingIntent(R.id.widget_title, pending)
            views.setOnClickPendingIntent(R.id.widget_prayer, pending)
            views.setOnClickPendingIntent(R.id.widget_remaining, pending)
            return views
        }
    }
}
