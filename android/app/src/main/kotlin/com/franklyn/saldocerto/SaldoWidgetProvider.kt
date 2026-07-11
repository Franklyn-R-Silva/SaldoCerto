package com.franklyn.saldocerto

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Home-screen widget showing the current month's balance ("saldo").
 *
 * Data is written from Dart (`SaldoHomeWidget`) via the home_widget plugin and
 * read here from [widgetData]. Tapping the widget opens the app. Falls back to
 * placeholders before the app has ever pushed a value.
 */
class SaldoWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.saldo_widget).apply {
                val label = widgetData.getString("saldo_label", null) ?: "Saldo do mês"
                val value = widgetData.getString("saldo_value", null) ?: "—"
                val month = widgetData.getString("saldo_month", null) ?: ""

                setTextViewText(R.id.saldo_label, label)
                setTextViewText(R.id.saldo_value, value)
                setTextViewText(R.id.saldo_month, month)

                // Tap anywhere on the widget → open the app.
                val open = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                )
                setOnClickPendingIntent(R.id.saldo_widget_root, open)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
