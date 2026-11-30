package com.betweenus.between_us.widget

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.widget.RemoteViews
import com.betweenus.between_us.R

class BetweenUsMediumWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        updateWidgets(context, appWidgetManager, appWidgetIds)
    }

    companion object {
        fun updateWidgets(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetIds: IntArray
        ) {
            val snapshot = BetweenUsWidgetHelper.readSnapshot(context)
            BetweenUsWidgetHelper.scheduleNearestExpiration(context, snapshot)
            for (appWidgetId in appWidgetIds) {
                val views = RemoteViews(context.packageName, R.layout.between_us_widget_medium)
                BetweenUsWidgetHelper.bindCommonViews(context, views, snapshot, isMedium = true)
                appWidgetManager.updateAppWidget(appWidgetId, views)
            }
        }
    }
}
