package com.emmyCodes775.x_streaks

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.os.Bundle
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin

class StreaksWidget : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            val options = appWidgetManager.getAppWidgetOptions(appWidgetId)
            val minWidth = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
            val minHeight = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT)

            // Fixed 7 rows, max 25 columns
            val rows = 7
            val maxColumns = 25

            // Calculate box size (unchanged)
            val paddingVertical = 16
            val marginPerBox = 2
            val totalMarginPerRow = marginPerBox * 2
            val availableHeight = minHeight - paddingVertical
            val boxSizeDp = (availableHeight / rows) - totalMarginPerRow
            val boxSizePx = (boxSizeDp * context.resources.displayMetrics.density).toInt()

            // Calculate current columns
            val paddingHorizontal = 16
            val availableWidth = minWidth - paddingHorizontal
            val boxSizeWithMarginDp = boxSizeDp + totalMarginPerRow
            val columns = (availableWidth / boxSizeWithMarginDp).coerceIn(1, maxColumns)

            val views = RemoteViews(context.packageName, R.layout.streaks_widget)
            views.setInt(R.id.contribution_grid, "setColumnCount", columns)
            views.setInt(R.id.contribution_grid, "setRowCount", rows)

            val data = HomeWidgetPlugin.getData(context)
            val gridViews = mutableListOf<RemoteViews>()

            // Calculate starting index for each row
            val startOffset = maxColumns - columns

            for (row in 0 until rows) {
                val rowStartIndex = row * maxColumns + startOffset
                for (col in 0 until columns) {
                    val boxIndex = rowStartIndex + col

                    val boxView = RemoteViews(context.packageName, R.layout.contribution_box)
                    boxView.setInt(R.id.contribution_box, "setMinimumWidth", boxSizePx)
                    boxView.setInt(R.id.contribution_box, "setMinimumHeight", boxSizePx)

                    // Get data for this specific box (1-based index)
                    val activityLevel = data.getInt("box_${boxIndex + 1}", 0)
                    val color = when (activityLevel) {
                        1 -> 0xFF9BE9A8.toInt()
                        2 -> 0xFF40C463.toInt()
                        3 -> 0xFF30A14E.toInt()
                        4 -> 0x00000000
                        else -> 0xFFEBEDF0.toInt()
                    }
                    boxView.setInt(R.id.contribution_box, "setBackgroundColor", color)
                    gridViews.add(boxView)
                }
            }

            views.removeAllViews(R.id.contribution_grid)
            gridViews.forEach { views.addView(R.id.contribution_grid, it) }

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle
    ) {
        onUpdate(context, appWidgetManager, intArrayOf(appWidgetId))
    }
}