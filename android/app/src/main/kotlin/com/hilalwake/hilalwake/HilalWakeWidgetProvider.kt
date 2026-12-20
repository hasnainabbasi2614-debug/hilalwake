package com.hilalwake.hilalwake

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.widget.RemoteViews

/// HilalWake home-screen widget v3.
///
/// WAQT aur English date layout ke TextClock se aate hain — Android
/// khud har minute (aur aadhi raat ko date) update karta hai, app
/// band ho tab bhi time live rehta hai; updatePeriodMillis par
/// depend nahi karte. Hijri date, agli namaz, Sehri/Iftar aur sheher
/// app SharedPreferences ("hilalwake_widget") se bharta hai jab bhi
/// settings/times badlen; 30-minute refresh sirf unhi ke liye hai.
///
/// Size: chhota widget (chauraai < 250dp ya unchaai < 105dp) compact
/// layout, warna bara layout — resize par bhi dobara chuna jata hai.
class HilalWakeWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (id in appWidgetIds) {
            updateOne(context, appWidgetManager, id)
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle?
    ) {
        updateOne(context, appWidgetManager, appWidgetId)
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
                updateOne(context, manager, id)
            }
        }

        /// Ek widget update karo; koi bhi ghalti ho to saada fallback
        /// layout lagao — launcher par error kabhi na dikhe.
        private fun updateOne(
            context: Context,
            manager: AppWidgetManager,
            appWidgetId: Int
        ) {
            try {
                manager.updateAppWidget(appWidgetId, buildViews(context, appWidgetId))
            } catch (e: Exception) {
                try {
                    val fallback = RemoteViews(
                        context.packageName,
                        R.layout.hilalwake_widget_fallback
                    )
                    val intent = Intent(context, MainActivity::class.java).apply {
                        flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                            Intent.FLAG_ACTIVITY_CLEAR_TOP
                    }
                    val pending = PendingIntent.getActivity(
                        context,
                        0,
                        intent,
                        PendingIntent.FLAG_UPDATE_CURRENT or
                            PendingIntent.FLAG_IMMUTABLE
                    )
                    fallback.setOnClickPendingIntent(R.id.widget_root, pending)
                    manager.updateAppWidget(appWidgetId, fallback)
                } catch (ignored: Exception) {
                    // Launcher phir bhi na mane to khamosh raho; agli
                    // update par dobara koshish hogi.
                }
            }
        }

        private fun isSmall(context: Context, appWidgetId: Int): Boolean {
            val options = AppWidgetManager.getInstance(context)
                .getAppWidgetOptions(appWidgetId)
            val minWidth = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 0)
            val minHeight = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 0)
            // Size maloom na ho (pehli baar) to bara layout.
            if (minWidth == 0 && minHeight == 0) return false
            return minWidth in 1..249 || minHeight in 1..104
        }

        private fun buildViews(context: Context, appWidgetId: Int): RemoteViews {
            val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            val small = isSmall(context, appWidgetId)
            val views = RemoteViews(
                context.packageName,
                if (small) R.layout.hilalwake_widget_small else R.layout.hilalwake_widget
            )
            fun text(key: String, fallback: String = ""): String =
                prefs.getString(key, fallback) ?: fallback

            views.setTextViewText(R.id.widget_hijri, text("hijri", "HilalWake"))
            // NOTE: widget_clock / widget_ampm / widget_gregorian
            // TextClock hain — un par setTextViewText NAHI lagana,
            // warna live ticking ruk sakti hai.
            if (small) {
                // Compact: ek line mein label + value.
                views.setTextViewText(R.id.widget_next, text("nextPrayer", "HilalWake"))
                views.setTextViewText(R.id.widget_sehri, text("sehri", "Sehri --:--"))
                views.setTextViewText(R.id.widget_iftar, text("iftar", "Iftar --:--"))
            } else {
                views.setTextViewText(
                    R.id.widget_next_label,
                    text("nextLabel", "NEXT PRAYER")
                )
                views.setTextViewText(
                    R.id.widget_next,
                    text("nextValue", text("nextPrayer", "--:--"))
                )
                views.setTextViewText(
                    R.id.widget_sehri_label,
                    text("sehriLabel", "SEHRI ENDS")
                )
                views.setTextViewText(
                    R.id.widget_sehri,
                    text("sehriValue", text("sehri", "--:--"))
                )
                views.setTextViewText(
                    R.id.widget_iftar_label,
                    text("iftarLabel", "IFTAR")
                )
                views.setTextViewText(
                    R.id.widget_iftar,
                    text("iftarValue", text("iftar", "--:--"))
                )
                views.setTextViewText(R.id.widget_city, text("city"))
            }
            // Tap opens the app.
            val intent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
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
