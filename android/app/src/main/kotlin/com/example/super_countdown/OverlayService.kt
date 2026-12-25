package com.example.super_countdown

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.graphics.Color
import android.graphics.PixelFormat
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.TextView
import org.json.JSONArray
import org.json.JSONObject
import kotlin.math.roundToInt

/**
 * Foreground service that keeps a semi-transparent, click-through countdown
 * overlay visible over any app. Root is used to grant the required permissions.
 */
class OverlayService : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private val windowManager: WindowManager by lazy {
        getSystemService(Context.WINDOW_SERVICE) as WindowManager
    }
    private var overlayView: TextView? = null
    private val unlockReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            // CE storage (SharedPreferences) becomes readable after unlock.
            refresh()
        }
    }

    private val tick = object : Runnable {
        override fun run() {
            refresh()
            handler.postDelayed(this, 30_000L)
        }
    }

    override fun onCreate() {
        super.onCreate()
        instance = this
        startForeground(NOTIFICATION_ID, buildNotification())
        addOverlay()
        runCatching {
            registerReceiver(unlockReceiver, IntentFilter(Intent.ACTION_USER_UNLOCKED))
        }
        tick.run()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        refresh()
        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        runCatching { unregisterReceiver(unlockReceiver) }
        handler.removeCallbacks(tick)
        overlayView?.let { runCatching { windowManager.removeView(it) } }
        overlayView = null
        if (instance === this) instance = null
        super.onDestroy()
    }

    internal fun refresh() {
        val view = overlayView ?: return
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val settings = parseSettings(prefs.getString(KEY_SETTINGS, null))
        if (!settings.enabled) {
            view.visibility = View.GONE
            return
        }
        val events = qualifyingEvents(
            prefs.getString(KEY_EVENTS, null),
            settings.thresholdDays,
        )
        if (events.isEmpty()) {
            view.visibility = View.GONE
            return
        }
        view.text = events.joinToString("\n") { "${it.title} · 剩 ${it.days} 天" }
        // Android caps window alpha at 0.8 for FLAG_NOT_TOUCHABLE windows.
        // Compensate so the effective opacity follows the configured value.
        view.alpha = (opacityFor(events.first().days, settings) / MAX_WINDOW_ALPHA)
            .coerceIn(0.0, 1.0).toFloat()
        view.visibility = View.VISIBLE
    }

    private fun addOverlay() {
        val density = resources.displayMetrics.density
        val view = TextView(this).apply {
            setTextColor(Color.WHITE)
            setBackgroundColor(Color.argb(200, 0, 0, 0))
            setPadding(
                (12 * density).roundToInt(),
                (6 * density).roundToInt(),
                (12 * density).roundToInt(),
                (6 * density).roundToInt(),
            )
            textSize = 15f
            setLineSpacing(4 * density, 1f)
        }
        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
            PixelFormat.TRANSLUCENT,
        ).apply {
            gravity = Gravity.TOP or Gravity.END
            x = (12 * density).roundToInt()
            y = (60 * density).roundToInt()
            alpha = MAX_WINDOW_ALPHA
        }
        windowManager.addView(view, params)
        overlayView = view
    }

    private fun parseSettings(raw: String?): Settings {
        if (raw == null) return Settings()
        return try {
            val o = JSONObject(raw)
            Settings(
                enabled = o.optBoolean("enabled", true),
                thresholdDays = o.optInt("thresholdDays", 30),
                initialOpacity = o.optDouble("initialOpacity", 0.4),
                maxOpacity = o.optDouble("maxOpacity", 1.0),
            )
        } catch (_: Exception) {
            Settings()
        }
    }

    /** Returns qualifying active events sorted by soonest target time. */
    private fun qualifyingEvents(raw: String?, thresholdDays: Int): List<ShownEvent> {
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
                val remainingMicros = targetAt - nowMicros
                if (remainingMicros <= 0) continue
                val days = remainingMicros / DAY_MICROS
                if (thresholdDays <= 0 || days <= thresholdDays) {
                    result.add(ShownEvent(event.optString("title", ""), days, targetAt))
                }
            }
            result.sortBy { it.targetAt }
            result
        } catch (_: Exception) {
            emptyList()
        }
    }

    /** Linear opacity from initial (at threshold days) to max (at 0 days). */
    private fun opacityFor(days: Long, settings: Settings): Double {
        val max = settings.maxOpacity.coerceIn(MIN_OPACITY, 1.0)
        val initial = settings.initialOpacity.coerceIn(MIN_OPACITY, 1.0)
        if (settings.thresholdDays <= 0) return max
        val ratio = ((settings.thresholdDays - days).toDouble() / settings.thresholdDays)
            .coerceIn(0.0, 1.0)
        return (initial + (max - initial) * ratio).coerceIn(MIN_OPACITY, 1.0)
    }

    private fun buildNotification(): Notification {
        runCatching {
            val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            manager.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID,
                    "倒计日提示框",
                    NotificationManager.IMPORTANCE_MIN,
                ).apply { description = "保持悬浮提示框运行" }
            )
        }
        return Notification.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.drawable.transparent_icon)
            .setContentTitle("倒计日")
            .setOngoing(true)
            .setPriority(Notification.PRIORITY_MIN)
            .build()
    }

    private data class Settings(
        val enabled: Boolean = true,
        val thresholdDays: Int = 30,
        val initialOpacity: Double = 0.4,
        val maxOpacity: Double = 1.0,
    )

    private data class ShownEvent(
        val title: String,
        val days: Long,
        val targetAt: Long,
    )

    companion object {
        private const val NOTIFICATION_ID = 1
        private const val CHANNEL_ID = "countdown_overlay"
        private const val PREFS_NAME = "FlutterSharedPreferences"
        private const val KEY_SETTINGS = "flutter.overlay_settings"
        private const val KEY_EVENTS = "flutter.countdown_events"
        private const val DAY_MICROS = 86_400_000_000L
        private const val MIN_OPACITY = 0.05
        private const val MAX_WINDOW_ALPHA = 0.8f

        @Volatile
        private var instance: OverlayService? = null

        fun start(context: Context) {
            context.startForegroundService(Intent(context, OverlayService::class.java))
        }

        fun refresh() {
            instance?.refresh()
        }
    }
}
