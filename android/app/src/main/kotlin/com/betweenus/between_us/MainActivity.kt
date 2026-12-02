package com.betweenus.between_us

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        ensureNotificationChannel()
    }

    /**
     * Creates the channel that `push-dispatch` targets (`channel_id` in
     * supabase/functions/push-dispatch/index.ts) and that is declared as the
     * FCM default channel in AndroidManifest.xml. Without it Android falls back
     * to the generic `fcm_fallback_notification_channel`.
     */
    private fun ensureNotificationChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = getSystemService(NotificationManager::class.java) ?: return
        val channel = NotificationChannel(
            CHANNEL_ID,
            "Between Us",
            NotificationManager.IMPORTANCE_DEFAULT
        ).apply {
            description = "Gentle updates from your partner"
            // Contents stay hidden on the lock screen by default.
            lockscreenVisibility = Notification.VISIBILITY_PRIVATE
        }
        manager.createNotificationChannel(channel)
    }

    private companion object {
        const val CHANNEL_ID = "between_us_channel"
    }
}
