package com.betweenus.between_us.widget

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.Build
import android.view.View
import android.widget.RemoteViews
import com.betweenus.between_us.MainActivity
import com.betweenus.between_us.R
import es.antonborri.home_widget.HomeWidgetPlugin
import java.text.SimpleDateFormat
import java.util.Locale
import java.util.TimeZone

object BetweenUsWidgetHelper {
    private const val EXPIRY_REQUEST_CODE = 5102

    data class WidgetSnapshot(
        val myName: String,
        val myAvatar: String,
        val myActivity: String,
        val myMood: String,
        val myAvailability: String,
        val myExpiresAtMillis: Long?,
        val partnerName: String,
        val partnerAvatar: String,
        val partnerActivity: String,
        val partnerMood: String,
        val partnerAvailability: String,
        val partnerExpiresAtMillis: Long?,
        val lastSyncAtMillis: Long?,
        val pendingRequest: String = ""
    )

    fun readSnapshot(context: Context): WidgetSnapshot {
        val prefs: SharedPreferences = HomeWidgetPlugin.getData(context)
        val now = System.currentTimeMillis()

        val myRawActivity = prefs.getString("my_activity", "relaxing") ?: "relaxing"
        val myExpires = parseIsoUtcMillis(prefs.getString("my_activity_expires_at", null))
        val myEffective = if (myExpires != null && now > myExpires) "relaxing" else myRawActivity

        val partnerRawActivity = prefs.getString("partner_activity", "relaxing") ?: "relaxing"
        val partnerExpires = parseIsoUtcMillis(prefs.getString("partner_activity_expires_at", null))
        val partnerEffective = if (partnerExpires != null && now > partnerExpires) "relaxing" else partnerRawActivity

        return WidgetSnapshot(
            myName = prefs.getString("my_name", "Me")?.ifBlank { "Me" } ?: "Me",
            myAvatar = prefs.getString("my_avatar_type", "boy")?.ifBlank { "boy" } ?: "boy",
            myActivity = myEffective,
            myMood = prefs.getString("my_mood", "normal")?.ifBlank { "normal" } ?: "normal",
            myAvailability = prefs.getString("my_availability", "available")?.ifBlank { "available" } ?: "available",
            myExpiresAtMillis = if (myEffective == "relaxing") null else myExpires,
            partnerName = prefs.getString("partner_name", "Partner")?.ifBlank { "Partner" } ?: "Partner",
            partnerAvatar = prefs.getString("partner_avatar_type", "girl")?.ifBlank { "girl" } ?: "girl",
            partnerActivity = partnerEffective,
            partnerMood = prefs.getString("partner_mood", "normal")?.ifBlank { "normal" } ?: "normal",
            partnerAvailability = prefs.getString("partner_availability", "available")?.ifBlank { "available" } ?: "available",
            partnerExpiresAtMillis = if (partnerEffective == "relaxing") null else partnerExpires,
            lastSyncAtMillis = parseIsoUtcMillis(prefs.getString("last_sync_at", null)),
            pendingRequest = prefs.getString("pending_request", "")?.trim() ?: ""
        )
    }

    fun resolveDrawableId(
        context: Context,
        avatar: String,
        activity: String,
        mood: String
    ): Int {
        val candidates = listOf(
            "${avatar}_${activity}_${mood}",
            "${avatar}_${activity}_normal",
            "${avatar}_base"
        )
        for (name in candidates) {
            val id = context.resources.getIdentifier(name, "drawable", context.packageName)
            if (id != 0) return id
        }
        return R.drawable.boy_base
    }

    fun availabilityDotDrawable(availability: String): Int {
        return when (availability) {
            "do_not_disturb" -> R.drawable.between_us_dot_dnd
            "reply_later" -> R.drawable.between_us_dot_reply_later
            else -> R.drawable.between_us_dot_available
        }
    }

    fun activityLabel(activity: String): String = when (activity) {
        "studying" -> "بذاكر"
        "at_work" -> "في العمل"
        "working" -> "بشتغل"
        "break" -> "استراحة"
        "sleeping" -> "نايم"
        else -> "مسترخي"
    }

    fun moodLabel(mood: String): String = when (mood) {
        "happy" -> "مبسوط"
        "calm" -> "هادي"
        "sad" -> "حزين"
        "upset" -> "متضايق"
        "missing_you" -> "وحشتني"
        else -> "عادي"
    }

    fun pendingRequestLabel(pending: String): String = when (pending) {
        "kiss" -> "• طلب بوسة 🤍"
        "hug" -> "• طلب حضن 🤍"
        else -> ""
    }

    fun formatSyncLabel(lastSyncMillis: Long?): Pair<String, Boolean> {
        if (lastSyncMillis == null) return Pair("لسه دلوقتي", false)
        val diffMs = System.currentTimeMillis() - lastSyncMillis
        val mins = diffMs / 60_000L
        val hours = mins / 60L
        return when {
            mins < 1 -> Pair("لسه دلوقتي", false)
            mins < 60 -> Pair("من $mins د", false)
            hours <= 6 -> Pair("من $hours س", false)
            else -> Pair("متحدّث من شوية", true)
        }
    }

    fun launchPendingIntent(context: Context): PendingIntent {
        val intent = Intent(context, MainActivity::class.java).apply {
            action = Intent.ACTION_VIEW
            data = Uri.parse("betweenus://home")
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        return PendingIntent.getActivity(
            context,
            0,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    fun scheduleNearestExpiration(context: Context, snapshot: WidgetSnapshot) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
        val alarmIntent = Intent(context, BetweenUsExpirationReceiver::class.java)
        val pendingIntent = PendingIntent.getBroadcast(
            context,
            EXPIRY_REQUEST_CODE,
            alarmIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val now = System.currentTimeMillis()
        val futureExpiries = listOfNotNull(
            snapshot.myExpiresAtMillis,
            snapshot.partnerExpiresAtMillis
        ).filter { it > now }

        val nearest = futureExpiries.minOrNull()
        if (nearest == null) {
            alarmManager.cancel(pendingIntent)
            pendingIntent.cancel()
            return
        }

        val triggerAtMillis = maxOf(nearest, now + 1_000L)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMillis, pendingIntent)
        } else {
            alarmManager.set(AlarmManager.RTC_WAKEUP, triggerAtMillis, pendingIntent)
        }
    }

    fun updateAllWidgets(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        val smallIds = manager.getAppWidgetIds(
            ComponentName(context, BetweenUsSmallWidgetProvider::class.java)
        )
        if (smallIds.isNotEmpty()) {
            BetweenUsSmallWidgetProvider.updateWidgets(context, manager, smallIds)
        }
        val mediumIds = manager.getAppWidgetIds(
            ComponentName(context, BetweenUsMediumWidgetProvider::class.java)
        )
        if (mediumIds.isNotEmpty()) {
            BetweenUsMediumWidgetProvider.updateWidgets(context, manager, mediumIds)
        }
    }

    fun bindCommonViews(context: Context, views: RemoteViews, snapshot: WidgetSnapshot, isMedium: Boolean) {
        views.setOnClickPendingIntent(R.id.widget_root, launchPendingIntent(context))
        views.setImageViewResource(
            R.id.my_avatar_img,
            resolveDrawableId(context, snapshot.myAvatar, snapshot.myActivity, snapshot.myMood)
        )
        views.setImageViewResource(
            R.id.partner_avatar_img,
            resolveDrawableId(context, snapshot.partnerAvatar, snapshot.partnerActivity, snapshot.partnerMood)
        )
        views.setImageViewResource(R.id.my_avail_dot, availabilityDotDrawable(snapshot.myAvailability))
        views.setImageViewResource(R.id.partner_avail_dot, availabilityDotDrawable(snapshot.partnerAvailability))
        views.setTextViewText(R.id.my_name_text, snapshot.myName)
        views.setTextViewText(R.id.partner_name_text, snapshot.partnerName)

        if (isMedium) {
            views.setTextViewText(
                R.id.my_status_text,
                "${activityLabel(snapshot.myActivity)} · ${moodLabel(snapshot.myMood)}"
            )
            views.setTextViewText(
                R.id.partner_status_text,
                "${activityLabel(snapshot.partnerActivity)} · ${moodLabel(snapshot.partnerMood)}"
            )
            val (syncText, stale) = formatSyncLabel(snapshot.lastSyncAtMillis)
            views.setTextViewText(R.id.sync_time_text, syncText)
            views.setViewVisibility(R.id.stale_badge, if (stale) View.VISIBLE else View.GONE)
        }

        val pendingLabel = pendingRequestLabel(snapshot.pendingRequest)
        if (pendingLabel.isNotEmpty()) {
            views.setTextViewText(R.id.pending_request_badge, pendingLabel)
            views.setViewVisibility(R.id.pending_request_badge, View.VISIBLE)
        } else {
            views.setViewVisibility(R.id.pending_request_badge, View.GONE)
        }
    }

    private fun parseIsoUtcMillis(raw: String?): Long? {
        if (raw.isNullOrBlank()) return null
        return try {
            val cleaned = raw.trim()
                .substringBefore(".")
                .removeSuffix("Z")
                .substringBefore("+")
            val sdf = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss", Locale.US).apply {
                timeZone = TimeZone.getTimeZone("UTC")
            }
            sdf.parse(cleaned)?.time
        } catch (_: Exception) {
            null
        }
    }
}
