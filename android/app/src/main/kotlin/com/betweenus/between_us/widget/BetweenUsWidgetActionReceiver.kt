package com.betweenus.between_us.widget

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.util.Log
import es.antonborri.home_widget.HomeWidgetBackgroundWorker
import es.antonborri.home_widget.HomeWidgetPlugin
import io.flutter.FlutterInjector
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone

class BetweenUsWidgetActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        if (intent == null) return
        val prefs = HomeWidgetPlugin.getData(context)

        when (intent.action) {
            ACTION_WIDGET_RESPOND -> {
                val requestId = intent.getStringExtra(EXTRA_REQUEST_ID)?.trim().orEmpty()
                val status = intent.getStringExtra(EXTRA_STATUS)?.trim().orEmpty()
                val requestType = intent.getStringExtra(EXTRA_REQUEST_TYPE)?.trim()
                    .orEmpty()
                    .ifBlank { "hug" }
                val variant = intent.getStringExtra(EXTRA_VARIANT)?.trim().orEmpty()
                if (requestId.isBlank() || (status != "accepted" && status != "rejected")) {
                    return
                }

                val nowMs = System.currentTimeMillis()
                val expiresMs = nowMs + 3 * 60_000L
                val nowIso = formatIsoUtc(nowMs)
                val expiresIso = formatIsoUtc(expiresMs)
                val requester = prefs.getString("partner_avatar_type", "")?.trim().orEmpty()

                prefs.edit()
                    .putString("pending_request", "")
                    .putString("pending_request_id", "")
                    .putString("pending_request_variant", "")
                    .putString("active_moment_type", requestType)
                    .putString("active_moment_variant", variant)
                    .putString("active_moment_status", status)
                    .putString("active_moment_expires_at", expiresIso)
                    .putString("active_moment_requester", requester)
                    .putString("last_sync_at", nowIso)
                    .commit()

                BetweenUsWidgetHelper.updateAllWidgets(context)

                try {
                    val loader = FlutterInjector.instance().flutterLoader()
                    loader.startInitialization(context)
                    loader.ensureInitializationComplete(context, null)

                    val uri = Uri.Builder()
                        .scheme("betweenus")
                        .authority("widget_respond")
                        .appendQueryParameter("id", requestId)
                        .appendQueryParameter("status", status)
                        .appendQueryParameter("type", requestType)
                        .appendQueryParameter("variant", variant)
                        .build()
                    val bgIntent = Intent("es.antonborri.home_widget.action.BACKGROUND").apply {
                        data = uri
                    }
                    HomeWidgetBackgroundWorker.enqueueWork(context, bgIntent)
                } catch (e: Exception) {
                    Log.e(TAG, "Failed to enqueue widget response worker", e)
                }
            }

            ACTION_WIDGET_DISMISS_MOMENT -> {
                prefs.edit()
                    .putString("active_moment_type", "")
                    .putString("active_moment_variant", "")
                    .putString("active_moment_status", "")
                    .putString("active_moment_expires_at", "")
                    .putString("active_moment_requester", "")
                    .commit()
                BetweenUsWidgetHelper.updateAllWidgets(context)
            }
        }
    }

    private fun formatIsoUtc(millis: Long): String {
        val sdf = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'", Locale.US).apply {
            timeZone = TimeZone.getTimeZone("UTC")
        }
        return sdf.format(Date(millis))
    }

    companion object {
        private const val TAG = "BetweenUsWidgetAction"
        const val ACTION_WIDGET_RESPOND = "com.betweenus.between_us.ACTION_WIDGET_RESPOND"
        const val ACTION_WIDGET_DISMISS_MOMENT = "com.betweenus.between_us.ACTION_WIDGET_DISMISS_MOMENT"
        const val EXTRA_REQUEST_ID = "extra_request_id"
        const val EXTRA_STATUS = "extra_status"
        const val EXTRA_REQUEST_TYPE = "extra_request_type"
        const val EXTRA_VARIANT = "extra_variant"
    }
}
