package com.hilalwake.hilalwake

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

/// HilalWake home-screen widget: Hijri + English date, next prayer,
/// Sehri end and Iftar times. The app saves fresh values into
/// SharedPreferences ("hilalwake_widget") whenever settings/times
/// change; Android also refreshes the widget every 30 minutes so the
/// date stays current.
class HilalWakeWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (id in appWidgetIds) {
            appWidgetManager.updateAppWidget(id, buildViews(context))
        }
    }

    companion object {
        const val PREFS = "hilalwake_widget"

        fun saveAndRefresh(context: Context, data: Map<String, String>) {
            val editor = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            for ((key, value) in data) editor.putString(key, value)
            editor.apply()
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, HilalWakeWidgetProvider::class.java)
            )
            for (id in ids) {
                manager.updateAppWidget(id, buildViews(context))
            }
        }

        private fun buildViews(context: Context): RemoteViews {
            val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            val views = RemoteViews(context.packageName, R.layout.hilalwake_widget)
            views.setTextViewText(
                R.id.widget_hijri,
                prefs.getString("hijri", "HilalWake") ?: "HilalWake"
            )
            views.setTextViewText(
                R.id.widget_gregorian,
                prefs.getString("gregorian", "Open the app to set your city") ?: ""
            )
            views.setTextViewText(
                R.id.widget_next,
                prefs.getString("nextPrayer", "") ?: ""
            )
            views.setTextViewText(
                R.id.widget_sehri,
                prefs.getString("sehri", "") ?: ""
            )
            views.setTextViewText(
                R.id.widget_iftar,
                prefs.getString("iftar", "") ?: ""
            )
            views.setTextViewText(
                R.id.widget_city,
                prefs.getString("city", "") ?: ""
            )
            // Tap opens the app.
            val intent = Intent(context, MainActivity::class.java)
            val pending = PendingIntent.getActivity(
                context,
                0,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_root, pending)
            return views
        }
    }
}
