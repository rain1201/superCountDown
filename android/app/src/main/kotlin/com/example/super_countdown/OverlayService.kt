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
import android.view.WindowManager
import android.widget.TextView
import org.json.JSONArray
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
        overlayView?.text = "倒计日 · ${activeCount()} 个进行中"
    }

    private fun addOverlay() {
        val density = resources.displayMetrics.density
        val view = TextView(this).apply {
            setTextColor(Color.WHITE)
            setBackgroundColor(Color.argb(130, 0, 0, 0))
            setPadding((12 * density).roundToInt(), (6 * density).roundToInt(),
                (12 * density).roundToInt(), (6 * density).roundToInt())
            textSize = 15f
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
        }
        windowManager.addView(view, params)
        overlayView = view
    }

    private fun activeCount(): Int {
        return try {
            val raw = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
                .getString("flutter.countdown_events", null) ?: return 0
            val events = JSONArray(raw)
            val nowMicros = System.currentTimeMillis() * 1000L
            var count = 0
            for (i in 0 until events.length()) {
                val event = events.getJSONObject(i)
                val startedAt = event.getLong("startedAt")
                val targetAt = if (event.has("durationMicros")) {
                    startedAt + event.getLong("durationMicros")
                } else {
                    event.getLong("targetAt")
                }
                if (targetAt > nowMicros) count++
            }
            count
        } catch (_: Exception) {
            0
        }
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

    companion object {
        private const val NOTIFICATION_ID = 1
        private const val CHANNEL_ID = "countdown_overlay"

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
