package com.example.super_countdown

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import org.json.JSONArray

/** Home-screen widget showing upcoming countdown events with its own fixed style. */
class CountdownWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        updateAll(context, appWidgetManager, appWidgetIds)
    }

    companion object {
        private const val PREFS_NAME = "FlutterSharedPreferences"
        private const val KEY_EVENTS = "flutter.countdown_events"
        private const val DAY_MICROS = 86_400_000_000L
        private const val MAX_LINES = 3

        fun updateAll(
            context: Context,
            manager: AppWidgetManager? = null,
            ids: IntArray? = null,
        ) {
            val mgr = manager ?: AppWidgetManager.getInstance(context)
            val widgetIds = ids
                ?: mgr.getAppWidgetIds(ComponentName(context, CountdownWidgetProvider::class.java))
            if (widgetIds.isEmpty()) return

            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val lines = activeEvents(prefs.getString(KEY_EVENTS, null))
                .take(MAX_LINES)
                .map { "${it.title} · 剩 ${it.days} 天" }
            val text = lines.ifEmpty { listOf("暂无倒计时") }.joinToString("\n")

            val views = RemoteViews(context.packageName, R.layout.widget_countdown)
            views.setTextViewText(R.id.widget_text, text)

            val intent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val pending = PendingIntent.getActivity(
                context,
                0,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            views.setOnClickPendingIntent(R.id.widget_root, pending)
            mgr.updateAppWidget(widgetIds, views)
        }

        private data class ShownEvent(val title: String, val days: Long, val targetAt: Long)

        /** Widget shows all active events, ignoring overlay settings and threshold. */
        private fun activeEvents(raw: String?): List<ShownEvent> {
            if (raw == null) return emptyList()
            return try {
                val arr = JSONArray(raw)
                val nowMicros = System.currentTimeMillis() * 1000L
                val result = mutableListOf<ShownEvent>()
                for (i in 0 until arr.length()) {
                    val event = arr.getJSONObject(i)
                    val startedAt = event.getLong("startedAt")
                    val targetAt = if (event.has("durationMicros")) {
                        startedAt + event.getLong("durationMicros")
                    } else {
                        event.getLong("targetAt")
                    }
                    val remaining = targetAt - nowMicros
                    if (remaining <= 0) continue
                    result.add(
                        ShownEvent(
                            event.optString("title", ""),
                            remaining / DAY_MICROS,
                            targetAt,
                        )
                    )
                }
                result.sortBy { it.targetAt }
                result
            } catch (_: Exception) {
                emptyList()
            }
        }
    }
}
