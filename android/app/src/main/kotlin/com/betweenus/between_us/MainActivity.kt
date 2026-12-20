package com.betweenus.between_us

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.os.Build
import android.os.Bundle
import com.betweenus.between_us.widget.BetweenUsMediumWidgetProvider
import com.betweenus.between_us.widget.BetweenUsSmallWidgetProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        ensureNotificationChannel()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WIDGET_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isPinSupported" -> {
                        val supported = Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
                            AppWidgetManager.getInstance(this).isRequestPinAppWidgetSupported
                        result.success(supported)
                    }
                    "pinWidget" -> {
                        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        val manager = AppWidgetManager.getInstance(this)
                        if (!manager.isRequestPinAppWidgetSupported) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        val size = call.argument<String>("size") ?: "medium"
                        val providerClass = if (size == "small") {
                            BetweenUsSmallWidgetProvider::class.java
                        } else {
                            BetweenUsMediumWidgetProvider::class.java
                        }
                        val requested = manager.requestPinAppWidget(
                            ComponentName(this, providerClass),
                            null,
                            null
                        )
                        result.success(requested)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    /**
     * Creates the channel that `push-dispatch` targets (`channel_id` in
     * supabase/functions/push-dispatch/index.ts) and that is declared as the
     * FCM default channel in AndroidManifest.xml.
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
            lockscreenVisibility = Notification.VISIBILITY_PRIVATE
        }
        manager.createNotificationChannel(channel)
    }

    private companion object {
        const val CHANNEL_ID = "between_us_channel"
        const val WIDGET_CHANNEL = "com.betweenus/between_us/widget"
    }
}
