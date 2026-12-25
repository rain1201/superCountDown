package com.example.super_countdown

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** Starts the persistent overlay service during direct boot or after app update. */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_LOCKED_BOOT_COMPLETED,
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED -> {
                runCatching { OverlayService.start(context) }
                runCatching { CountdownWidgetProvider.updateAll(context) }
            }
        }
    }
}
