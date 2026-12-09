package lk.lagnachat.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * Home screen widget "අද". The app saves 7 days of text keyed by date
 * (lib/widget/home_widget_sync.dart); this picks today's. If the app has
 * not been opened for a week, it asks the user to open it.
 */
class TodayWidget : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        val head = widgetData.getString("${today}_head", null)
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.today_widget).apply {
                if (head == null) {
                    setTextViewText(R.id.widget_head, context.applicationInfo.loadLabel(context.packageManager))
                    setTextViewText(R.id.widget_title, "අද පලාපල බලන්න app එක open කරන්න")
                    setViewVisibility(R.id.widget_rahu, View.GONE)
                    setViewVisibility(R.id.widget_tip, View.GONE)
                } else {
                    setTextViewText(R.id.widget_head, head)
                    setTextViewText(R.id.widget_title, widgetData.getString("${today}_title", ""))
                    setTextViewText(R.id.widget_rahu, widgetData.getString("${today}_rahu", ""))
                    val tip = widgetData.getString("${today}_tip", "") ?: ""
                    setTextViewText(R.id.widget_tip, tip)
                    setViewVisibility(R.id.widget_rahu, View.VISIBLE)
                    setViewVisibility(R.id.widget_tip, if (tip.isEmpty()) View.GONE else View.VISIBLE)
                }
                setOnClickPendingIntent(R.id.widget_root, HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java))
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
