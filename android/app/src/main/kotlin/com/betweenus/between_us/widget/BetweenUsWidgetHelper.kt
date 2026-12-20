package com.betweenus.between_us.widget

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.res.Configuration
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RadialGradient
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.Typeface
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.text.Layout
import android.text.StaticLayout
import android.text.TextPaint
import android.view.View
import android.widget.RemoteViews
import com.betweenus.between_us.MainActivity
import com.betweenus.between_us.R
import es.antonborri.home_widget.HomeWidgetPlugin
import java.text.SimpleDateFormat
import java.util.Locale
import java.util.TimeZone
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt
import kotlin.math.sqrt

object BetweenUsWidgetHelper {
    private const val EXPIRY_REQUEST_CODE = 5102
    private const val ACCEPT_REQUEST_CODE = 5111
    private const val DECLINE_REQUEST_CODE = 5112
    private const val DISMISS_REQUEST_CODE = 5113
    private const val NOTE_BUBBLE_TTL_MS = 6 * 3600_000L
    private const val MAX_BINDER_BITMAP_BYTES = 860_000
    // 4 frames * 240 KB = 960 KB max uncompressed IPC payload (safe under binder limit).
    private const val MAX_ANIM_FRAME_BYTES = 240_000

    @Volatile
    private var cachedCuteTypeface: Typeface? = null

    data class OutfitHex(
        val primary: String = "",
        val secondary: String = "",
        val tertiary: String = ""
    )

    /**
     * Theme palette read directly from Dart-computed `wt_*` keys (ADR-ENV-28).
     * Falls back safely to Modern Twilight (سحر الشفق) defaults if prefs predate V2.
     */
    data class WidgetPalette(
        val bgTop: Int = Color.parseColor("#061338"),
        val bgMid: Int = Color.parseColor("#0A173E"),
        val bgBottom: Int = Color.parseColor("#0D1B44"),
        val glass: Int = Color.parseColor("#13214E"),
        val border: Int = Color.parseColor("#9681D9"),
        val textPrimary: Int = Color.parseColor("#F5F3FF"),
        val textSecondary: Int = Color.parseColor("#D5D1EC"),
        val accent: Int = Color.parseColor("#A794F0"),
        val onAccent: Int = Color.parseColor("#1B1438"),
        val accentOnSurface: Int = Color.parseColor("#E2D9FF"),
        val heart: Int = Color.parseColor("#E2D9FF"),
        val haloBoy: Int = Color.parseColor("#3365CA"),
        val haloGirl: Int = Color.parseColor("#9681D9"),
        val bubbleBg: Int = Color.parseColor("#152456"),
        val bubbleMe: Int = Color.parseColor("#73A8BA"),
        val bubblePartner: Int = Color.parseColor("#A794F0"),
        val pillBg: Int = Color.parseColor("#061338"),
        val availAvailable: Int = Color.parseColor("#73A8BA"),
        val availCanCall: Int = Color.parseColor("#4DD0A1"),
        val availReplyLater: Int = Color.parseColor("#FFD54F"),
        val availDnd: Int = Color.parseColor("#F08FA1"),
        val star: Int = Color.parseColor("#F5F3FF"),
        val glow: Int = Color.parseColor("#A794F0"),
        val isLight: Boolean = false
    )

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
        val pendingRequest: String = "",
        val pendingRequestId: String = "",
        val pendingRequestVariant: String = "",
        val activeMomentType: String = "",
        val activeMomentVariant: String = "",
        val activeMomentStatus: String = "",
        val activeMomentExpiresAtMillis: Long? = null,
        val activeMomentRequester: String = "",
        val latestNoteText: String = "",
        val latestNoteSender: String = "",
        val latestNoteAtMillis: Long? = null,
        val myOutfit: OutfitHex = OutfitHex(),
        val partnerOutfit: OutfitHex = OutfitHex(),
        val showNote: Boolean = true,
        val showAvailability: Boolean = true,
        val showLabels: Boolean = true,
        val showSync: Boolean = true,
        val animEnabled: Boolean = true,
        val palette: WidgetPalette = WidgetPalette()
    )

    fun readPalette(prefs: SharedPreferences): WidgetPalette {
        val d = WidgetPalette()
        fun col(key: String, fallback: Int): Int {
            val raw = prefs.getString(key, null) ?: return fallback
            return parseHexColor(raw) ?: fallback
        }
        val isLight = prefs.getString("wt_is_light", "0") == "1"
        val rawStar = prefs.getString("wt_star", null)
        val starColor = when {
            isLight -> 0
            rawStar == null -> d.star
            rawStar.isBlank() -> 0
            else -> parseHexColor(rawStar) ?: d.star
        }
        return WidgetPalette(
            bgTop = col("wt_bg_top", d.bgTop),
            bgMid = col("wt_bg_mid", d.bgMid),
            bgBottom = col("wt_bg_bottom", d.bgBottom),
            glass = col("wt_glass", d.glass),
            border = col("wt_border", d.border),
            textPrimary = col("wt_text_primary", d.textPrimary),
            textSecondary = col("wt_text_secondary", d.textSecondary),
            accent = col("wt_accent", d.accent),
            onAccent = col("wt_on_accent", d.onAccent),
            accentOnSurface = col("wt_accent_on_surface", d.accentOnSurface),
            heart = col("wt_heart", d.heart),
            haloBoy = col("wt_halo_boy", d.haloBoy),
            haloGirl = col("wt_halo_girl", d.haloGirl),
            bubbleBg = col("wt_bubble_bg", d.bubbleBg),
            bubbleMe = col("wt_bubble_me", d.bubbleMe),
            bubblePartner = col("wt_bubble_partner", d.bubblePartner),
            pillBg = col("wt_pill_bg", d.pillBg),
            availAvailable = col("wt_avail_available", d.availAvailable),
            availCanCall = col("wt_avail_can_call", d.availCanCall),
            availReplyLater = col("wt_avail_reply_later", d.availReplyLater),
            availDnd = col("wt_avail_do_not_disturb", d.availDnd),
            star = starColor,
            glow = col("wt_glow", d.glow),
            isLight = isLight
        )
    }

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
            myName = prefs.getString("my_name", "أنا")?.ifBlank { "أنا" } ?: "أنا",
            myAvatar = prefs.getString("my_avatar_type", "boy")?.ifBlank { "boy" } ?: "boy",
            myActivity = myEffective,
            myMood = prefs.getString("my_mood", "normal")?.ifBlank { "normal" } ?: "normal",
            myAvailability = prefs.getString("my_availability", "available")?.ifBlank { "available" } ?: "available",
            myExpiresAtMillis = if (myEffective == "relaxing") null else myExpires,
            partnerName = prefs.getString("partner_name", "إحنا")?.ifBlank { "إحنا" } ?: "إحنا",
            partnerAvatar = prefs.getString("partner_avatar_type", "girl")?.ifBlank { "girl" } ?: "girl",
            partnerActivity = partnerEffective,
            partnerMood = prefs.getString("partner_mood", "normal")?.ifBlank { "normal" } ?: "normal",
            partnerAvailability = prefs.getString("partner_availability", "available")?.ifBlank { "available" } ?: "available",
            partnerExpiresAtMillis = if (partnerEffective == "relaxing") null else partnerExpires,
            lastSyncAtMillis = parseIsoUtcMillis(prefs.getString("last_sync_at", null)),
            pendingRequest = prefs.getString("pending_request", "")?.trim() ?: "",
            pendingRequestId = prefs.getString("pending_request_id", "")?.trim() ?: "",
            pendingRequestVariant = prefs.getString("pending_request_variant", "")?.trim() ?: "",
            activeMomentType = prefs.getString("active_moment_type", "")?.trim() ?: "",
            activeMomentVariant = prefs.getString("active_moment_variant", "")?.trim() ?: "",
            activeMomentStatus = prefs.getString("active_moment_status", "")?.trim() ?: "",
            activeMomentExpiresAtMillis = parseIsoUtcMillis(prefs.getString("active_moment_expires_at", null)),
            activeMomentRequester = prefs.getString("active_moment_requester", "")?.trim() ?: "",
            latestNoteText = prefs.getString("latest_note_text", "")?.trim() ?: "",
            latestNoteSender = prefs.getString("latest_note_sender", "")?.trim() ?: "",
            latestNoteAtMillis = parseIsoUtcMillis(prefs.getString("latest_note_at", null)),
            myOutfit = OutfitHex(
                primary = prefs.getString("my_outfit_primary", "")?.trim() ?: "",
                secondary = prefs.getString("my_outfit_secondary", "")?.trim() ?: "",
                tertiary = prefs.getString("my_outfit_tertiary", "")?.trim() ?: ""
            ),
            partnerOutfit = OutfitHex(
                primary = prefs.getString("partner_outfit_primary", "")?.trim() ?: "",
                secondary = prefs.getString("partner_outfit_secondary", "")?.trim() ?: "",
                tertiary = prefs.getString("partner_outfit_tertiary", "")?.trim() ?: ""
            ),
            showNote = prefs.getString("widget_show_note", "1") != "0",
            showAvailability = prefs.getString("widget_show_availability", "1") != "0",
            showLabels = prefs.getString("widget_show_labels", "1") != "0",
            showSync = prefs.getString("widget_show_sync", "1") != "0",
            animEnabled = prefs.getString("widget_anim_enabled", "1") != "0",
            palette = readPalette(prefs)
        )
    }

    private fun tier2FallbackMood(activity: String, mood: String): String = when (activity) {
        "sleeping" -> "calm"
        "break" -> if (mood == "upset") "sad" else "happy"
        "relaxing" -> "happy"
        else -> "normal"
    }

    private fun drawableForScene(sceneKey: String): Int? = when (sceneKey) {
        "boy_base" -> R.drawable.boy_base
        "boy_studying_normal" -> R.drawable.boy_studying_normal
        "boy_studying_missing_you" -> R.drawable.boy_studying_missing_you
        "boy_at_work_normal" -> R.drawable.boy_at_work_normal
        "boy_working_normal" -> R.drawable.boy_working_normal
        "boy_coding_normal" -> R.drawable.boy_coding_normal
        "boy_break_happy" -> R.drawable.boy_break_happy
        "boy_break_sad" -> R.drawable.boy_break_sad
        "boy_sleeping_calm" -> R.drawable.boy_sleeping_calm
        "boy_sleeping_missing_you" -> R.drawable.boy_sleeping_missing_you
        "boy_relaxing_happy" -> R.drawable.boy_relaxing_happy
        "girl_base" -> R.drawable.girl_base
        "girl_studying_normal" -> R.drawable.girl_studying_normal
        "girl_studying_missing_you" -> R.drawable.girl_studying_missing_you
        "girl_at_work_normal" -> R.drawable.girl_at_work_normal
        "girl_working_normal" -> R.drawable.girl_working_normal
        "girl_coding_normal" -> R.drawable.girl_coding_normal
        "girl_homework_normal" -> R.drawable.girl_homework_normal
        "girl_break_happy" -> R.drawable.girl_break_happy
        "girl_break_sad" -> R.drawable.girl_break_sad
        "girl_sleeping_calm" -> R.drawable.girl_sleeping_calm
        "girl_sleeping_missing_you" -> R.drawable.girl_sleeping_missing_you
        "girl_relaxing_happy" -> R.drawable.girl_relaxing_happy
        "together_studying" -> R.drawable.together_studying
        "together_sleeping" -> R.drawable.together_sleeping
        "together_hug" -> R.drawable.together_hug
        "together_kiss_cheek" -> R.drawable.together_kiss_cheek
        "together_kiss_cheek_girl" -> R.drawable.together_kiss_cheek_girl
        "together_kiss_head" -> R.drawable.together_kiss_head
        "together_kiss_head_girl" -> R.drawable.together_kiss_head_girl
        "together_sad" -> R.drawable.together_sad
        "together_im_here" -> R.drawable.together_im_here
        else -> null
    }

    fun resolveScenePair(avatar: String, activity: String, mood: String): Pair<String, Int> {
        val candidates = mutableListOf(
            "${avatar}_${activity}_${mood}",
            "${avatar}_${activity}_${tier2FallbackMood(activity, mood)}",
            "${avatar}_${activity}_normal"
        )
        if (activity == "coding") {
            candidates.add("${avatar}_working_normal")
        }
        if (activity == "homework" || activity == "coding") {
            candidates.add("${avatar}_studying_normal")
        }
        candidates.add("${avatar}_base")
        for (name in candidates) {
            val id = drawableForScene(name)
            if (id != null) return Pair(name, id)
        }
        return if (avatar == "girl") {
            Pair("girl_base", R.drawable.girl_base)
        } else {
            Pair("boy_base", R.drawable.boy_base)
        }
    }

    fun resolveDrawableId(
        @Suppress("UNUSED_PARAMETER") context: Context,
        avatar: String,
        activity: String,
        mood: String
    ): Int = resolveScenePair(avatar, activity, mood).second

    fun availabilityColor(availability: String, palette: WidgetPalette = WidgetPalette()): Int = when (availability) {
        "do_not_disturb" -> palette.availDnd
        "reply_later" -> palette.availReplyLater
        "can_call" -> palette.availCanCall
        else -> palette.availAvailable
    }

    fun availabilityShortLabel(availability: String, avatar: String = "boy"): String {
        val isGirl = avatar == "girl"
        return when (availability) {
            "do_not_disturb" -> if (isGirl) "مشغولة" else "مشغول"
            "reply_later" -> "هرد بعدين"
            "can_call" -> if (isGirl) "تقدر ترن" else "تقدري ترني"
            else -> if (isGirl) "فاضية" else "فاضي"
        }
    }

    fun activityLabel(activity: String, avatar: String = "boy"): String {
        val isGirl = avatar == "girl"
        return when (activity) {
            "studying" -> "بذاكر"
            "at_work" -> if (isGirl) "في الجامعة" else "في الشغل"
            "working" -> if (isGirl) "بنضّف البيت" else "شغال على حاجة"
            "coding" -> "ببرمج"
            "homework" -> if (isGirl) "بكتب واجبات" else "بكتب ملاحظات"
            "break" -> "باخد بريك"
            "sleeping" -> if (isGirl) "نايمة" else "نايم"
            else -> if (isGirl) "رايقة" else "رايق"
        }
    }

    fun moodLabel(mood: String, avatar: String = "boy"): String {
        val isGirl = avatar == "girl"
        return when (mood) {
            "happy" -> if (isGirl) "مبسوطة" else "مبسوط"
            "calm" -> if (isGirl) "هادية" else "هادي"
            "sad" -> if (isGirl) "حزينة" else "حزين"
            "upset" -> if (isGirl) "متضايقة" else "متضايق"
            "missing_you" -> if (isGirl) "وحشتني" else "وحشتيني"
            else -> "عادي"
        }
    }

    fun pendingRequestLabel(
        pending: String,
        variant: String = "",
        isGirl: Boolean = false
    ): String = when (pending) {
        "kiss" -> when (variant) {
            "cheek" -> "• بوسة (على الخد) 💋"
            "head" -> "• بوسة (على الرأس) 💋"
            else -> if (isGirl) "• بوسة مستنياكي 💋" else "• بوسة مستنياك 💋"
        }
        "hug" -> "• طلب حضن 🫂♥"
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

    private fun formatRemaining(expiresAtMillis: Long?, now: Long): String {
        if (expiresAtMillis == null || expiresAtMillis <= now) return ""
        val mins = max(1L, (expiresAtMillis - now + 59_999L) / 60_000L)
        return if (mins >= 60L) {
            val hrs = mins / 60L
            "باقي $hrs س"
        } else {
            "باقي $mins د"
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
            snapshot.partnerExpiresAtMillis,
            snapshot.activeMomentExpiresAtMillis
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

    private fun hasActiveMoment(snapshot: WidgetSnapshot, now: Long = System.currentTimeMillis()): Boolean {
        if (snapshot.activeMomentType.isBlank()) return false
        val exp = snapshot.activeMomentExpiresAtMillis
        return exp == null || exp > now
    }

    private fun actionRespondPendingIntent(
        context: Context,
        requestCode: Int,
        requestId: String,
        status: String,
        requestType: String,
        variant: String
    ): PendingIntent {
        val intent = Intent(context, BetweenUsWidgetActionReceiver::class.java).apply {
            action = BetweenUsWidgetActionReceiver.ACTION_WIDGET_RESPOND
            putExtra(BetweenUsWidgetActionReceiver.EXTRA_REQUEST_ID, requestId)
            putExtra(BetweenUsWidgetActionReceiver.EXTRA_STATUS, status)
            putExtra(BetweenUsWidgetActionReceiver.EXTRA_REQUEST_TYPE, requestType)
            putExtra(BetweenUsWidgetActionReceiver.EXTRA_VARIANT, variant)
        }
        return PendingIntent.getBroadcast(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    private fun actionDismissPendingIntent(context: Context): PendingIntent {
        val intent = Intent(context, BetweenUsWidgetActionReceiver::class.java).apply {
            action = BetweenUsWidgetActionReceiver.ACTION_WIDGET_DISMISS_MOMENT
        }
        return PendingIntent.getBroadcast(
            context,
            DISMISS_REQUEST_CODE,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    private fun renderPillBgBitmap(
        wPx: Int,
        hPx: Int,
        fillColor: Int,
        strokeColor: Int = 0,
        strokePx: Float = 0f
    ): Bitmap {
        val bmp = Bitmap.createBitmap(max(1, wPx), max(1, hPx), Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)
        val inset = if (strokeColor != 0 && strokePx > 0f) strokePx / 2f else 0f
        val rect = RectF(inset, inset, wPx - inset, hPx - inset)
        val r = rect.height() / 2f
        canvas.drawRoundRect(rect, r, r, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = fillColor })
        if (strokeColor != 0 && strokePx > 0f) {
            canvas.drawRoundRect(
                rect,
                r,
                r,
                Paint(Paint.ANTI_ALIAS_FLAG).apply {
                    style = Paint.Style.STROKE
                    strokeWidth = strokePx
                    color = strokeColor
                }
            )
        }
        return bmp
    }

    private fun renderBadgeBitmap(
        context: Context,
        text: String,
        fillColor: Int,
        strokeColor: Int,
        textColor: Int,
        isMedium: Boolean
    ): Bitmap {
        val d = context.resources.displayMetrics.density.coerceAtLeast(1.5f)
        val hPx = ((if (isMedium) 26f else 20f) * d).roundToInt().coerceAtLeast(24)
        val padH = (if (isMedium) 14f else 9f) * d
        val strokePx = if (strokeColor != 0) max(1.5f, 1.0f * d) else 0f
        val tp = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            color = textColor
            textSize = (if (isMedium) 11.5f else 9.5f) * d
            typeface = cuteTypeface(context)
            textAlign = Paint.Align.CENTER
        }
        val textW = tp.measureText(text)
        val wPx = (textW + padH * 2f + strokePx * 2f).roundToInt().coerceAtLeast(hPx * 2)
        val bmp = renderPillBgBitmap(wPx, hPx, fillColor, strokeColor, strokePx)
        val canvas = Canvas(bmp)
        val fm = tp.fontMetrics
        val baseline = hPx / 2f - (fm.ascent + fm.descent) / 2f
        canvas.drawText(text, wPx / 2f, baseline, tp)
        return bmp
    }

    private fun applyButtonTheme(
        context: Context,
        views: RemoteViews,
        palette: WidgetPalette,
        isMedium: Boolean
    ) {
        val d = context.resources.displayMetrics.density.coerceAtLeast(1.5f)
        val btnH = ((if (isMedium) 34f else 30f) * d).roundToInt()
        val btnW = ((if (isMedium) 156f else 92f) * d).roundToInt()
        val strokePx = max(1.5f, 1.1f * d)

        val acceptBmp = renderPillBgBitmap(
            wPx = btnW,
            hPx = btnH,
            fillColor = palette.accent
        )
        views.setImageViewBitmap(R.id.widget_btn_accept_bg_img, acceptBmp)
        views.setTextColor(R.id.widget_btn_accept_label, palette.onAccent)

        val declineBmp = renderPillBgBitmap(
            wPx = btnW,
            hPx = btnH,
            fillColor = withAlpha(palette.glass, if (palette.isLight) 242 else 224),
            strokeColor = withAlpha(palette.border, if (palette.isLight) 210 else 145),
            strokePx = strokePx
        )
        views.setImageViewBitmap(R.id.widget_btn_decline_bg_img, declineBmp)
        views.setTextColor(R.id.widget_btn_decline_label, palette.textPrimary)

        val dismissSize = ((if (isMedium) 34f else 28f) * d).roundToInt()
        val dismissBmp = renderPillBgBitmap(
            wPx = dismissSize,
            hPx = dismissSize,
            fillColor = withAlpha(palette.glass, if (palette.isLight) 244 else 220),
            strokeColor = withAlpha(palette.border, if (palette.isLight) 215 else 155),
            strokePx = strokePx
        )
        views.setImageViewBitmap(R.id.widget_btn_dismiss_bg_img, dismissBmp)
        views.setTextColor(R.id.widget_btn_dismiss_label, palette.textPrimary)
    }

    fun bindCommonViews(
        context: Context,
        views: RemoteViews,
        snapshot: WidgetSnapshot,
        isMedium: Boolean,
        options: Bundle? = null
    ) {
        val palette = snapshot.palette
        views.setOnClickPendingIntent(R.id.widget_root, launchPendingIntent(context))
        applyButtonTheme(context, views, palette, isMedium)

        val hasPendingRequest = snapshot.pendingRequest == "hug" || snapshot.pendingRequest == "kiss"
        val canActOnPending = hasPendingRequest && snapshot.pendingRequestId.isNotBlank()
        val showMoment = !hasPendingRequest && hasActiveMoment(snapshot)

        if (showMoment) {
            views.setViewVisibility(R.id.widget_request_actions, View.GONE)
            views.setViewVisibility(R.id.widget_moment_badge, View.VISIBLE)
            val (badgeFill, badgeStroke, badgeTextColor) = when {
                snapshot.activeMomentStatus == "rejected" -> Triple(
                    withAlpha(palette.glass, if (palette.isLight) 244 else 228),
                    withAlpha(palette.border, 190),
                    palette.textPrimary
                )
                snapshot.activeMomentType == "cheer_up" -> Triple(
                    palette.availAvailable,
                    0,
                    if (palette.isLight) Color.WHITE else Color.parseColor("#0B1B24")
                )
                else -> Triple(palette.accent, 0, palette.onAccent)
            }
            views.setImageViewBitmap(
                R.id.widget_moment_badge,
                renderBadgeBitmap(
                    context = context,
                    text = momentBadgeText(snapshot),
                    fillColor = badgeFill,
                    strokeColor = badgeStroke,
                    textColor = badgeTextColor,
                    isMedium = isMedium
                )
            )
            views.setViewVisibility(R.id.widget_btn_dismiss_moment, View.VISIBLE)
            views.setOnClickPendingIntent(
                R.id.widget_btn_dismiss_moment,
                actionDismissPendingIntent(context)
            )

            if (snapshot.animEnabled) {
                views.setViewVisibility(R.id.widget_canvas_img, View.GONE)
                views.setViewVisibility(R.id.widget_anim_flipper, View.VISIBLE)
                views.setImageViewBitmap(
                    R.id.widget_anim_frame_0,
                    renderMomentFrameBitmap(context, snapshot, isMedium, options, 0)
                )
                views.setImageViewBitmap(
                    R.id.widget_anim_frame_1,
                    renderMomentFrameBitmap(context, snapshot, isMedium, options, 1)
                )
                views.setImageViewBitmap(
                    R.id.widget_anim_frame_2,
                    renderMomentFrameBitmap(context, snapshot, isMedium, options, 2)
                )
                views.setImageViewBitmap(
                    R.id.widget_anim_frame_3,
                    renderMomentFrameBitmap(context, snapshot, isMedium, options, 3)
                )
            } else {
                views.setViewVisibility(R.id.widget_anim_flipper, View.GONE)
                views.setViewVisibility(R.id.widget_canvas_img, View.VISIBLE)
                views.setImageViewBitmap(
                    R.id.widget_canvas_img,
                    renderMomentFrameBitmap(context, snapshot, isMedium, options, 1)
                )
            }
            return
        }

        views.setViewVisibility(R.id.widget_anim_flipper, View.GONE)
        views.setViewVisibility(R.id.widget_btn_dismiss_moment, View.GONE)
        views.setViewVisibility(R.id.widget_canvas_img, View.VISIBLE)
        if (hasPendingRequest) {
            views.setViewVisibility(R.id.widget_moment_badge, View.VISIBLE)
            views.setImageViewBitmap(
                R.id.widget_moment_badge,
                renderBadgeBitmap(
                    context = context,
                    text = pendingRequestLabel(
                        snapshot.pendingRequest,
                        snapshot.pendingRequestVariant,
                        snapshot.myAvatar == "girl"
                    ),
                    fillColor = palette.accent,
                    strokeColor = 0,
                    textColor = palette.onAccent,
                    isMedium = isMedium
                )
            )
        } else {
            views.setViewVisibility(R.id.widget_moment_badge, View.GONE)
        }

        val bitmap = renderWidgetBitmap(context, snapshot, isMedium, options, reserveActionsSpace = canActOnPending)
        views.setImageViewBitmap(R.id.widget_canvas_img, bitmap)

        if (canActOnPending) {
            views.setViewVisibility(R.id.widget_request_actions, View.VISIBLE)
            views.setOnClickPendingIntent(
                R.id.widget_btn_accept,
                actionRespondPendingIntent(
                    context = context,
                    requestCode = ACCEPT_REQUEST_CODE,
                    requestId = snapshot.pendingRequestId,
                    status = "accepted",
                    requestType = snapshot.pendingRequest,
                    variant = snapshot.pendingRequestVariant
                )
            )
            views.setOnClickPendingIntent(
                R.id.widget_btn_decline,
                actionRespondPendingIntent(
                    context = context,
                    requestCode = DECLINE_REQUEST_CODE,
                    requestId = snapshot.pendingRequestId,
                    status = "rejected",
                    requestType = snapshot.pendingRequest,
                    variant = snapshot.pendingRequestVariant
                )
            )
        } else {
            views.setViewVisibility(R.id.widget_request_actions, View.GONE)
        }
    }

    private fun cuteTypeface(context: Context): Typeface {
        cachedCuteTypeface?.let { return it }
        return try {
            val tf = Typeface.createFromAsset(context.assets, "fonts/BalooBhaijaan2.ttf")
            cachedCuteTypeface = tf
            tf
        } catch (_: Exception) {
            Typeface.DEFAULT_BOLD
        }
    }

    private fun computeWidgetDimensions(
        context: Context,
        isMedium: Boolean,
        options: Bundle?,
        maxBytes: Int
    ): Triple<Int, Int, Float> {
        val minW = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 0) ?: 0
        val maxW = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH, 0) ?: 0
        val minH = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 0) ?: 0
        val maxH = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0) ?: 0
        val isLandscape =
            context.resources.configuration.orientation == Configuration.ORIENTATION_LANDSCAPE
        val wDp = (if (isLandscape) (if (maxW > 40) maxW else minW) else minW)
            .let { if (it > 40) it else if (isMedium) 310 else 150 }.toFloat()
        val hDp = (if (isLandscape) minH else (if (maxH > 40) maxH else minH))
            .let { if (it > 40) it else 158 }.toFloat()

        val density = context.resources.displayMetrics.density.coerceIn(1.5f, 2.5f)
        val rawWpx = wDp * density
        val rawHpx = hDp * density
        val maxPixels = maxBytes / 4f
        val areaScale = if (rawWpx * rawHpx > maxPixels) {
            sqrt(maxPixels / (rawWpx * rawHpx))
        } else {
            1f
        }
        val scale = density * areaScale
        val width = max(160, (wDp * scale).roundToInt())
        val height = max(120, (hDp * scale).roundToInt())
        return Triple(width, height, scale)
    }

    private fun withAlpha(color: Int, alpha: Int): Int =
        Color.argb(alpha.coerceIn(0, 255), Color.red(color), Color.green(color), Color.blue(color))

    private fun drawThemedCardAndSky(
        canvas: Canvas,
        width: Int,
        height: Int,
        palette: WidgetPalette,
        dp: (Float) -> Float,
        starPhase: Int = 0
    ) {
        val radius = dp(22f)
        val inset = dp(0.75f)
        val cardRect = RectF(inset, inset, width - inset, height - inset)

        val bgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = LinearGradient(
                0f, 0f, width * 0.25f, height.toFloat(),
                intArrayOf(palette.bgTop, palette.bgMid, palette.bgBottom),
                floatArrayOf(0f, 0.52f, 1f),
                Shader.TileMode.CLAMP
            )
        }
        canvas.drawRoundRect(cardRect, radius, radius, bgPaint)

        // Soft ambient upper-center glow matching theme accent
        val glowPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = RadialGradient(
                width * 0.5f,
                height * 0.22f,
                max(20f, width * 0.55f),
                intArrayOf(
                    withAlpha(palette.glow, if (palette.isLight) 24 else 42),
                    Color.TRANSPARENT
                ),
                floatArrayOf(0f, 1f),
                Shader.TileMode.CLAMP
            )
        }
        canvas.save()
        val clipPath = Path().apply { addRoundRect(cardRect, radius, radius, Path.Direction.CW) }
        canvas.clipPath(clipPath)
        canvas.drawRect(cardRect, glowPaint)

        // Stars strictly in upper sky (y <= 0.42f) on Night themes only — never near names!
        if (!palette.isLight && palette.star != 0) {
            val starPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.FILL }
            val stars = arrayOf(
                floatArrayOf(0.08f, 0.14f, 1.3f, 155f),
                floatArrayOf(0.22f, 0.09f, 1.0f, 120f),
                floatArrayOf(0.39f, 0.18f, 0.9f, 100f),
                floatArrayOf(0.56f, 0.10f, 1.4f, 175f),
                floatArrayOf(0.75f, 0.11f, 1.1f, 140f),
                floatArrayOf(0.91f, 0.16f, 1.3f, 160f),
                floatArrayOf(0.15f, 0.34f, 0.85f, 90f),
                floatArrayOf(0.86f, 0.36f, 0.9f, 95f)
            )
            stars.forEachIndexed { idx, s ->
                val twinkle = if ((idx + starPhase) % 2 == 0) 1.0f else 0.65f
                starPaint.color = withAlpha(palette.star, (s[3] * twinkle).roundToInt())
                canvas.drawCircle(width * s[0], height * s[1], dp(s[2]), starPaint)
            }
        }
        canvas.restore()

        // Crisp subtle border around card
        val strokePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = dp(1.2f)
            color = withAlpha(palette.border, if (palette.isLight) 165 else 95)
        }
        canvas.drawRoundRect(cardRect, radius, radius, strokePaint)
    }

    private fun renderWidgetBitmap(
        context: Context,
        snapshot: WidgetSnapshot,
        isMedium: Boolean,
        options: Bundle?,
        reserveActionsSpace: Boolean = false
    ): Bitmap {
        val (width, height, scale) = computeWidgetDimensions(
            context,
            isMedium,
            options,
            MAX_BINDER_BITMAP_BYTES
        )
        fun dp(v: Float): Float = v * scale
        val palette = snapshot.palette

        val out = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(out)
        val tf = cuteTypeface(context)

        drawThemedCardAndSky(canvas, width, height, palette, ::dp)

        val now = System.currentTimeMillis()
        val pendingLabel = pendingRequestLabel(
            snapshot.pendingRequest,
            snapshot.pendingRequestVariant,
            snapshot.myAvatar == "girl"
        )

        // Micro-header on Medium when no urgent pending badge occupies top center
        val showMicroHeader = isMedium && pendingLabel.isEmpty()
        if (showMicroHeader) {
            val brandPaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
                color = palette.accentOnSurface
                textSize = dp(9.5f)
                typeface = tf
                textAlign = Paint.Align.RIGHT
            }
            val brandText = "بينّا"
            val brandRightX = width - dp(12f)
            val brandBaseline = dp(16f)
            canvas.drawText(brandText, brandRightX, brandBaseline, brandPaint)
            val brandW = brandPaint.measureText(brandText)
            drawHeart(
                canvas,
                brandRightX - brandW - dp(6.5f),
                brandBaseline - dp(3.4f),
                dp(3.7f),
                palette.heart
            )

            if (snapshot.showSync) {
                val (syncText, stale) = formatSyncLabel(snapshot.lastSyncAtMillis)
                val syncPaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
                    color = if (stale) palette.availReplyLater else withAlpha(palette.textSecondary, 210)
                    textSize = dp(8.5f)
                    typeface = tf
                    textAlign = Paint.Align.LEFT
                }
                val prefixX = if (stale) dp(20f) else dp(12f)
                if (stale) {
                    val dotP = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = palette.availReplyLater }
                    canvas.drawCircle(dp(14f), dp(13f), dp(2.6f), dotP)
                }
                canvas.drawText(syncText, prefixX, dp(16f), syncPaint)
            }
        }

        val topOffset = when {
            pendingLabel.isNotEmpty() -> dp(if (isMedium) 36f else 28f)
            showMicroHeader -> dp(21f)
            else -> dp(7f)
        }

        val hasFreshNote = snapshot.showNote &&
            snapshot.latestNoteText.isNotBlank() &&
            snapshot.latestNoteAtMillis != null &&
            (now - snapshot.latestNoteAtMillis) in 0L..NOTE_BUBBLE_TTL_MS

        var smallBubbleResv = 0f
        if (hasFreshNote && !isMedium) {
            val (smallLayout, _) = measureSpeechBubble(
                text = snapshot.latestNoteText,
                typeface = tf,
                maxBubbleW = width - dp(12f),
                textSizeSp = 8.4f,
                padX = dp(7f),
                textColor = palette.textPrimary,
                dp = ::dp
            )
            smallBubbleResv = smallLayout.height + dp(9f) + dp(5f) + dp(2f)
        }

        val actionsReserved = if (reserveActionsSpace) dp(if (isMedium) 43f else 35f) else 0f
        val bottomReserved = when {
            isMedium && snapshot.showAvailability && snapshot.showLabels -> dp(48f)
            isMedium && (snapshot.showAvailability || snapshot.showLabels) -> dp(33f)
            isMedium -> dp(19f)
            else -> dp(21f)
        }

        val contentTop = topOffset + smallBubbleResv
        val availStageH = max(dp(42f), (height - actionsReserved - bottomReserved - dp(6f)) - contentTop)
        val widthCapFactor = if (!isMedium) 0.42f else if (hasFreshNote) 0.34f else 0.39f
        val avatarSize = min(
            availStageH * (if (isMedium) 0.94f else 0.96f),
            width * widthCapFactor
        ).coerceIn(dp(44f), dp(122f))

        val usedH = avatarSize + bottomReserved
        val freeY = max(0f, (height - actionsReserved - contentTop - dp(4f)) - usedH)
        val stageTop = contentTop + freeY / 2f
        val stageBottom = stageTop + avatarSize

        val partnerCx = width * (if (hasFreshNote && isMedium) 0.22f else 0.26f)
        val myCx = width * (if (hasFreshNote && isMedium) 0.78f else 0.74f)
        val avatarCy = stageBottom - avatarSize / 2f

        val togetherKey = if (snapshot.myActivity == snapshot.partnerActivity) {
            "together_${snapshot.myActivity}"
        } else {
            null
        }
        val togetherRes = togetherKey?.let { drawableForScene(it) }
        val boyOutfit = if (snapshot.myAvatar == "boy") snapshot.myOutfit else snapshot.partnerOutfit
        val girlOutfit = if (snapshot.myAvatar == "girl") snapshot.myOutfit else snapshot.partnerOutfit
        val heartCy = if (hasFreshNote && isMedium) {
            stageBottom - avatarSize * 0.21f
        } else {
            avatarCy
        }

        if (togetherKey != null && togetherRes != null && !hasFreshNote) {
            val togetherBox = min(availStageH * 0.86f, width * 0.58f).coerceIn(dp(58f), dp(132f))
            val togetherCy = avatarCy + dp(4f)
            drawHalo(canvas, width * 0.5f, togetherCy, togetherBox * 0.58f, "girl", palette)
            val togetherBmp = loadAndRecolorTogether(context, togetherKey, togetherRes, boyOutfit, girlOutfit)
            drawBitmapInBox(canvas, togetherBmp, width * 0.5f, togetherCy, togetherBox)

            if (isMedium && pendingLabel.isEmpty()) {
                val pillText = "مع بعض دلوقتي 🤍"
                val pillPaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
                    color = palette.accentOnSurface
                    textSize = dp(8.2f)
                    typeface = tf
                    textAlign = Paint.Align.CENTER
                }
                val pw = pillPaint.measureText(pillText) + dp(14f)
                val ph = dp(15f)
                val py = dp(6f)
                val pRect = RectF(width * 0.5f - pw / 2f, py, width * 0.5f + pw / 2f, py + ph)
                canvas.drawRoundRect(
                    pRect, ph / 2f, ph / 2f,
                    Paint(Paint.ANTI_ALIAS_FLAG).apply { color = withAlpha(palette.pillBg, 220) }
                )
                canvas.drawRoundRect(
                    pRect, ph / 2f, ph / 2f,
                    Paint(Paint.ANTI_ALIAS_FLAG).apply {
                        style = Paint.Style.STROKE
                        strokeWidth = dp(0.9f)
                        color = withAlpha(palette.accent, 155)
                    }
                )
                val fm = pillPaint.fontMetrics
                canvas.drawText(pillText, width * 0.5f, pRect.centerY() - (fm.ascent + fm.descent) / 2f, pillPaint)
            }
        } else {
            drawHalo(canvas, partnerCx, avatarCy, avatarSize * 0.60f, snapshot.partnerAvatar, palette)
            drawHalo(canvas, myCx, avatarCy, avatarSize * 0.60f, snapshot.myAvatar, palette)

            val partnerPair = resolveScenePair(snapshot.partnerAvatar, snapshot.partnerActivity, snapshot.partnerMood)
            val myPair = resolveScenePair(snapshot.myAvatar, snapshot.myActivity, snapshot.myMood)

            val partnerBmp = loadAndRecolorCharacter(context, partnerPair.first, partnerPair.second, snapshot.partnerAvatar, snapshot.partnerOutfit)
            val myBmp = loadAndRecolorCharacter(context, myPair.first, myPair.second, snapshot.myAvatar, snapshot.myOutfit)

            drawBitmapInBox(canvas, partnerBmp, partnerCx, avatarCy, avatarSize)
            drawBitmapInBox(canvas, myBmp, myCx, avatarCy, avatarSize)

            val heartCx = width * 0.50f
            val heartGlow = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                shader = RadialGradient(
                    heartCx, heartCy, dp(18f),
                    intArrayOf(
                        withAlpha(palette.glow, if (palette.isLight) 65 else 125),
                        Color.TRANSPARENT
                    ),
                    null,
                    Shader.TileMode.CLAMP
                )
            }
            canvas.drawCircle(heartCx, heartCy, dp(18f), heartGlow)
            drawHeart(canvas, heartCx, heartCy, dp(if (isMedium) 7.5f else 6.2f), palette.heart)
        }

        if (hasFreshNote) {
            val fromMe = snapshot.latestNoteSender != "partner"
            val bubbleBorder = if (fromMe) palette.bubbleMe else palette.bubblePartner
            if (isMedium) {
                val partnerHeadEdge = partnerCx + avatarSize * 0.24f
                val myHeadEdge = myCx - avatarSize * 0.24f
                drawSideSpeechBubble(
                    canvas = canvas,
                    text = snapshot.latestNoteText,
                    typeface = tf,
                    leftLimit = partnerHeadEdge + dp(3f),
                    rightLimit = myHeadEdge - dp(3f),
                    topLimit = max(topOffset + dp(2f), stageTop - dp(4f)),
                    maxBubbleBottom = heartCy - dp(12f),
                    anchorY = avatarCy - avatarSize * 0.22f,
                    anchorHeadX = if (fromMe) myCx else partnerCx,
                    widgetW = width.toFloat(),
                    pointsRight = fromMe,
                    bgColor = withAlpha(palette.bubbleBg, if (palette.isLight) 244 else 232),
                    borderColor = bubbleBorder,
                    textColor = palette.textPrimary,
                    dp = ::dp
                )
            } else {
                val targetHeadX = if (fromMe) myCx else partnerCx
                drawTopSpeechBubble(
                    canvas = canvas,
                    text = snapshot.latestNoteText,
                    typeface = tf,
                    anchorX = targetHeadX,
                    widgetW = width.toFloat(),
                    topY = topOffset + dp(1f),
                    bgColor = withAlpha(palette.bubbleBg, if (palette.isLight) 244 else 232),
                    borderColor = bubbleBorder,
                    textColor = palette.textPrimary,
                    dp = ::dp
                )
            }
        }

        // Names + ringed availability dot (Small) or name + availability pill (Medium)
        val namePaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            color = palette.textPrimary
            textSize = dp(if (isMedium) 11f else 9.8f)
            typeface = tf
        }
        val nameBaseline = stageBottom + dp(12f)
        if (isMedium) {
            drawNameWithDot(canvas, partnerCx, nameBaseline, snapshot.partnerName, snapshot.partnerAvailability, palette, namePaint, showDot = !snapshot.showAvailability, dp = ::dp)
            drawNameWithDot(canvas, myCx, nameBaseline, snapshot.myName, snapshot.myAvailability, palette, namePaint, showDot = !snapshot.showAvailability, dp = ::dp)

            var nextY = nameBaseline + dp(4f)
            if (snapshot.showAvailability) {
                val pillH = dp(14.5f)
                drawAvailabilityPill(canvas, partnerCx, nextY, pillH, snapshot.partnerAvailability, snapshot.partnerAvatar, palette, tf, ::dp)
                drawAvailabilityPill(canvas, myCx, nextY, pillH, snapshot.myAvailability, snapshot.myAvatar, palette, tf, ::dp)
                nextY += pillH + dp(2f)
            }
            if (snapshot.showLabels) {
                val statusPaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
                    color = palette.textSecondary
                    textSize = dp(8.8f)
                    typeface = tf
                    textAlign = Paint.Align.CENTER
                }
                val pBase = "${activityLabel(snapshot.partnerActivity, snapshot.partnerAvatar)} · ${moodLabel(snapshot.partnerMood, snapshot.partnerAvatar)}"
                val mBase = "${activityLabel(snapshot.myActivity, snapshot.myAvatar)} · ${moodLabel(snapshot.myMood, snapshot.myAvatar)}"
                val pRem = if (snapshot.showSync) formatRemaining(snapshot.partnerExpiresAtMillis, now) else ""
                val mRem = if (snapshot.showSync) formatRemaining(snapshot.myExpiresAtMillis, now) else ""
                val pText = if (pRem.isNotEmpty()) "$pBase · $pRem" else pBase
                val mText = if (mRem.isNotEmpty()) "$mBase · $mRem" else mBase
                val statusMaxW = min(width * 0.44f, (min(partnerCx, width - myCx) - dp(4f)) * 2f)
                val labelBaseline = min(height - actionsReserved - dp(6f), nextY + dp(9.5f))
                canvas.drawText(ellipsize(pText, statusPaint, statusMaxW), partnerCx, labelBaseline, statusPaint)
                canvas.drawText(ellipsize(mText, statusPaint, statusMaxW), myCx, labelBaseline, statusPaint)
            }
        } else {
            drawNameWithDot(canvas, partnerCx, nameBaseline, snapshot.partnerName, snapshot.partnerAvailability, palette, namePaint, showDot = snapshot.showAvailability, dp = ::dp)
            drawNameWithDot(canvas, myCx, nameBaseline, snapshot.myName, snapshot.myAvailability, palette, namePaint, showDot = snapshot.showAvailability, dp = ::dp)
        }

        return out
    }

    private fun drawAvailabilityPill(
        canvas: Canvas,
        cx: Float,
        topY: Float,
        pillH: Float,
        availability: String,
        avatar: String,
        palette: WidgetPalette,
        tf: Typeface,
        dp: (Float) -> Float
    ) {
        val label = availabilityShortLabel(availability, avatar)
        val dotColor = availabilityColor(availability, palette)
        val textPaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            color = palette.textPrimary
            textSize = dp(7.8f)
            typeface = tf
            textAlign = Paint.Align.LEFT
        }
        val textW = textPaint.measureText(label)
        val dotR = dp(2.7f)
        val gap = dp(3.5f)
        val padH = dp(6.5f)
        val pillW = padH * 2f + dotR * 2f + gap + textW
        val rect = RectF(cx - pillW / 2f, topY, cx + pillW / 2f, topY + pillH)
        val r = pillH / 2f

        canvas.drawRoundRect(
            rect, r, r,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = withAlpha(palette.pillBg, if (palette.isLight) 235 else 198)
            }
        )
        canvas.drawRoundRect(
            rect, r, r,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                style = Paint.Style.STROKE
                strokeWidth = dp(0.9f)
                color = withAlpha(dotColor, 150)
            }
        )

        val dotCx = rect.left + padH + dotR
        val dotCy = rect.centerY()
        canvas.drawCircle(dotCx, dotCy, dotR + dp(1.4f), Paint(Paint.ANTI_ALIAS_FLAG).apply { color = withAlpha(dotColor, 65) })
        canvas.drawCircle(dotCx, dotCy, dotR, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = dotColor })

        val fm = textPaint.fontMetrics
        val textBaseline = rect.centerY() - (fm.ascent + fm.descent) / 2f
        canvas.drawText(label, dotCx + dotR + gap, textBaseline, textPaint)
    }

    private fun momentBadgeText(snapshot: WidgetSnapshot): String {
        val isGirl = snapshot.myAvatar == "girl"
        return when {
            snapshot.activeMomentType == "hug" && snapshot.activeMomentStatus == "accepted" ->
                "حضن دافي بينّا 🫂♥"
            snapshot.activeMomentType == "kiss" && snapshot.activeMomentStatus == "accepted" ->
                if (snapshot.activeMomentVariant == "head") "بوسة على الراس 💋♥" else "بوسة على الخد 💋♥"
            snapshot.activeMomentStatus == "rejected" ->
                "مش دلوقتي، بس لسه بينّا ♥"
            snapshot.activeMomentType == "cheer_up" ->
                if (isGirl) "فرفشي ✨ أنا جنبك" else "فرفش ✨ أنا جنبك"
            snapshot.activeMomentType == "im_here" ->
                "أنا هنا جنبك ♥"
            snapshot.activeMomentType == "thinking_of_you" ->
                if (isGirl) "بفكر فيكي دلوقتي 💭🤍" else "بفكر فيك دلوقتي 💭🤍"
            snapshot.activeMomentType == "good_night" ->
                if (isGirl) "تصبحي على خير 🌙🤍" else "تصبح على خير 🌙🤍"
            else -> "لحظة بينّا 🤍"
        }
    }

    private fun renderMomentFrameBitmap(
        context: Context,
        snapshot: WidgetSnapshot,
        isMedium: Boolean,
        options: Bundle?,
        frameIndex: Int
    ): Bitmap {
        val (width, height, scale) = computeWidgetDimensions(
            context,
            isMedium,
            options,
            MAX_ANIM_FRAME_BYTES
        )
        fun dp(v: Float): Float = v * scale
        val palette = snapshot.palette
        val out = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(out)

        val idx = frameIndex.coerceIn(0, 3)
        // Smooth 4-frame heartbeat pulse & vertical float
        val pulse = floatArrayOf(0.95f, 1.01f, 1.05f, 0.99f)[idx]
        val glowAlpha = intArrayOf(80, 128, 175, 118)[idx]
        val bobY = floatArrayOf(dp(2.5f), -dp(1.2f), -dp(3.5f), dp(0.6f))[idx]
        val heartLift = floatArrayOf(0f, -dp(5f), -dp(10f), -dp(4f))[idx]

        drawThemedCardAndSky(canvas, width, height, palette, ::dp, starPhase = idx)

        val stageTop = dp(if (isMedium) 36f else 28f)
        val stageBottom = height - dp(8f)
        val stageCy = (stageTop + stageBottom) / 2f
        val availH = max(dp(48f), stageBottom - stageTop)

        val boyOutfit = if (snapshot.myAvatar == "boy") snapshot.myOutfit else snapshot.partnerOutfit
        val girlOutfit = if (snapshot.myAvatar == "girl") snapshot.myOutfit else snapshot.partnerOutfit

        val isTogetherGesture = snapshot.activeMomentStatus == "accepted" ||
            snapshot.activeMomentStatus == "rejected" ||
            snapshot.activeMomentType == "im_here"
        val girlKissesBoy = snapshot.activeMomentRequester == "boy"
        val gestureSceneKey = when {
            snapshot.activeMomentStatus == "rejected" -> "together_sad"
            snapshot.activeMomentType == "im_here" -> "together_im_here"
            snapshot.activeMomentType == "kiss" && snapshot.activeMomentVariant == "head" ->
                if (girlKissesBoy) "together_kiss_head_girl" else "together_kiss_head"
            snapshot.activeMomentType == "kiss" ->
                if (girlKissesBoy) "together_kiss_cheek_girl" else "together_kiss_cheek"
            snapshot.activeMomentType == "hug" -> "together_hug"
            else -> null
        }

        val auraRadius = min(availH * 0.62f, width * 0.42f) * pulse
        val auraBase = if (snapshot.activeMomentStatus == "rejected") palette.textSecondary else palette.glow
        val auraPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = RadialGradient(
                width * 0.5f,
                stageCy,
                max(10f, auraRadius),
                intArrayOf(
                    withAlpha(auraBase, if (palette.isLight) glowAlpha / 2 else glowAlpha),
                    Color.TRANSPARENT
                ),
                floatArrayOf(0.22f, 1.0f),
                Shader.TileMode.CLAMP
            )
        }
        canvas.drawCircle(width * 0.5f, stageCy, max(10f, auraRadius), auraPaint)

        if (isTogetherGesture && gestureSceneKey != null) {
            val gestureRes = drawableForScene(gestureSceneKey)
            val gestureBmp = if (gestureRes != null) {
                loadAndRecolorTogether(context, gestureSceneKey, gestureRes, boyOutfit, girlOutfit)
            } else {
                null
            }
            val boxSize = min(availH * 0.96f, width * 0.72f).coerceIn(dp(58f), dp(148f)) * pulse
            drawBitmapInBox(canvas, gestureBmp, width * 0.5f, stageCy + bobY * 0.35f, boxSize)

            if (snapshot.activeMomentStatus == "accepted") {
                val h1Color = if (idx % 2 == 0) palette.availDnd else palette.heart
                val h2Color = if (idx % 2 == 1) palette.availReplyLater else palette.accent
                drawHeart(canvas, width * 0.20f, stageCy - dp(12f) + heartLift, dp(6.2f) * pulse, h1Color)
                drawHeart(canvas, width * 0.80f, stageCy - dp(8f) - heartLift * 0.8f, dp(5.8f) * pulse, h2Color)
                drawHeart(canvas, width * 0.26f, stageTop + dp(14f) + heartLift * 0.6f, dp(5.0f) * pulse, h1Color)
                drawSparkle(canvas, width * 0.14f, stageCy + dp(14f) - bobY, dp(4.5f), palette.availReplyLater)
                drawSparkle(canvas, width * 0.86f, stageCy + dp(12f) + bobY, dp(4.5f), palette.availReplyLater)
            } else {
                drawHeart(canvas, width * 0.5f, stageTop + dp(10f) + bobY, dp(5.2f), palette.accent)
            }
        } else {
            val partnerPair = resolveScenePair(snapshot.partnerAvatar, snapshot.partnerActivity, snapshot.partnerMood)
            val myPair = resolveScenePair(snapshot.myAvatar, snapshot.myActivity, snapshot.myMood)
            val partnerBmp = loadAndRecolorCharacter(context, partnerPair.first, partnerPair.second, snapshot.partnerAvatar, snapshot.partnerOutfit)
            val myBmp = loadAndRecolorCharacter(context, myPair.first, myPair.second, snapshot.myAvatar, snapshot.myOutfit)

            val avatarSize = min(availH * 0.92f, width * 0.38f).coerceIn(dp(44f), dp(116f))
            val partnerCx = width * 0.30f
            val myCx = width * 0.70f
            drawHalo(canvas, partnerCx, stageCy, avatarSize * 0.60f * pulse, snapshot.partnerAvatar, palette)
            drawHalo(canvas, myCx, stageCy, avatarSize * 0.60f * pulse, snapshot.myAvatar, palette)
            drawBitmapInBox(canvas, partnerBmp, partnerCx, stageCy + bobY * 0.35f, avatarSize)
            drawBitmapInBox(canvas, myBmp, myCx, stageCy - bobY * 0.35f, avatarSize)

            val accent = when (snapshot.activeMomentType) {
                "cheer_up", "good_night" -> palette.availReplyLater
                else -> palette.heart
            }
            drawHeart(canvas, width * 0.5f, stageCy + heartLift * 0.35f, dp(8.5f) * pulse, accent)
            drawSparkle(canvas, width * 0.14f, stageCy - dp(16f) + bobY, dp(5f) * pulse, palette.availReplyLater)
            drawSparkle(canvas, width * 0.86f, stageCy - dp(16f) - bobY, dp(5f) * pulse, palette.availReplyLater)
        }

        return out
    }

    private fun drawSparkle(canvas: Canvas, cx: Float, cy: Float, r: Float, color: Int) {
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            this.color = color
            style = Paint.Style.FILL
        }
        val path = Path().apply {
            moveTo(cx, cy - r * 1.4f)
            lineTo(cx + r * 0.38f, cy - r * 0.38f)
            lineTo(cx + r * 1.4f, cy)
            lineTo(cx + r * 0.38f, cy + r * 0.38f)
            lineTo(cx, cy + r * 1.4f)
            lineTo(cx - r * 0.38f, cy + r * 0.38f)
            lineTo(cx - r * 1.4f, cy)
            lineTo(cx - r * 0.38f, cy - r * 0.38f)
            close()
        }
        canvas.drawPath(path, paint)
    }

    private fun drawHalo(canvas: Canvas, cx: Float, cy: Float, radius: Float, avatar: String, palette: WidgetPalette) {
        val color = if (avatar == "girl") palette.haloGirl else palette.haloBoy
        val centerAlpha = if (palette.isLight) 42 else 82
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = RadialGradient(
                cx, cy, radius,
                intArrayOf(withAlpha(color, centerAlpha), Color.TRANSPARENT),
                floatArrayOf(0.25f, 1.0f),
                Shader.TileMode.CLAMP
            )
        }
        canvas.drawCircle(cx, cy, radius, paint)
    }

    private fun drawBitmapInBox(canvas: Canvas, bmp: Bitmap?, cx: Float, cy: Float, boxSize: Float) {
        if (bmp == null) return
        val half = boxSize / 2f
        val dst = RectF(cx - half, cy - half, cx + half, cy + half)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
        canvas.drawBitmap(bmp, null, dst, paint)
    }

    private fun drawHeart(canvas: Canvas, cx: Float, cy: Float, size: Float, color: Int) {
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            this.color = color
            style = Paint.Style.FILL
        }
        val path = Path().apply {
            moveTo(cx, cy + size * 0.72f)
            cubicTo(cx - size * 1.15f, cy + size * 0.1f, cx - size * 0.9f, cy - size * 0.85f, cx, cy - size * 0.28f)
            cubicTo(cx + size * 0.9f, cy - size * 0.85f, cx + size * 1.15f, cy + size * 0.1f, cx, cy + size * 0.72f)
            close()
        }
        canvas.drawPath(path, paint)
    }

    private fun drawNameWithDot(
        canvas: Canvas,
        cx: Float,
        baselineY: Float,
        name: String,
        availability: String,
        palette: WidgetPalette,
        paint: TextPaint,
        showDot: Boolean,
        dp: (Float) -> Float
    ) {
        val label = ellipsize(name, paint, dp(96f))
        if (!showDot) {
            paint.textAlign = Paint.Align.CENTER
            canvas.drawText(label, cx, baselineY, paint)
            return
        }
        val textW = paint.measureText(label)
        val dotR = dp(3.0f)
        val gap = dp(4f)
        val totalW = textW + gap + dotR * 2f
        val startX = cx - totalW / 2f

        val dotColor = availabilityColor(availability, palette)
        val fm = paint.fontMetrics
        val midY = baselineY + (fm.ascent + fm.descent) / 2f
        canvas.drawCircle(startX + dotR, midY, dotR + dp(1.4f), Paint(Paint.ANTI_ALIAS_FLAG).apply { color = withAlpha(dotColor, 65) })
        canvas.drawCircle(startX + dotR, midY, dotR, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = dotColor })
        paint.textAlign = Paint.Align.LEFT
        canvas.drawText(label, startX + dotR * 2f + gap, baselineY, paint)
    }

    private fun measureSpeechBubble(
        text: String,
        typeface: Typeface,
        maxBubbleW: Float,
        textSizeSp: Float,
        padX: Float,
        textColor: Int,
        dp: (Float) -> Float
    ): Pair<StaticLayout, Float> {
        val textPaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            color = textColor
            textSize = dp(textSizeSp)
            this.typeface = typeface
        }
        val innerMaxW = max(24, (maxBubbleW - padX * 2f).roundToInt())
        val layout = StaticLayout.Builder.obtain(text, 0, text.length, textPaint, innerMaxW)
            .setAlignment(Layout.Alignment.ALIGN_CENTER)
            .setMaxLines(2)
            .setEllipsize(android.text.TextUtils.TruncateAt.END)
            .build()
        var lineMaxW = 0f
        for (i in 0 until layout.lineCount) {
            lineMaxW = max(lineMaxW, layout.getLineWidth(i))
        }
        return Pair(layout, lineMaxW)
    }

    private fun drawSideSpeechBubble(
        canvas: Canvas,
        text: String,
        typeface: Typeface,
        leftLimit: Float,
        rightLimit: Float,
        topLimit: Float,
        maxBubbleBottom: Float,
        anchorY: Float,
        anchorHeadX: Float,
        widgetW: Float,
        pointsRight: Boolean,
        bgColor: Int,
        borderColor: Int,
        textColor: Int,
        dp: (Float) -> Float
    ) {
        val tailW = dp(5.5f)
        val availW = rightLimit - leftLimit - tailW
        if (availW < dp(64f)) {
            drawTopSpeechBubble(
                canvas = canvas,
                text = text,
                typeface = typeface,
                anchorX = anchorHeadX,
                widgetW = widgetW,
                topY = topLimit,
                bgColor = bgColor,
                borderColor = borderColor,
                textColor = textColor,
                dp = dp
            )
            return
        }

        val padX = dp(7f)
        val padY = dp(4f)
        val maxBubbleW = min(availW, dp(140f))
        val (layout, lineMaxW) = measureSpeechBubble(text, typeface, maxBubbleW, 8.6f, padX, textColor, dp)
        val bubbleW = min(availW, max(dp(38f), lineMaxW + padX * 2f))
        val bubbleH = layout.height + padY * 2f

        val left: Float
        val right: Float
        if (pointsRight) {
            right = rightLimit - tailW
            left = max(leftLimit, right - bubbleW)
        } else {
            left = leftLimit + tailW
            right = min(rightLimit, left + bubbleW)
        }
        val clampedBottomTop = max(topLimit, maxBubbleBottom - bubbleH)
        val top = min(max(topLimit, anchorY - bubbleH / 2f), clampedBottomTop)
        val rect = RectF(left, top, right, top + bubbleH)
        val r = dp(10f)

        val bgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = bgColor }
        val strokePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = borderColor
            style = Paint.Style.STROKE
            strokeWidth = dp(1.2f)
        }
        canvas.drawRoundRect(rect, r, r, bgPaint)
        canvas.drawRoundRect(rect, r, r, strokePaint)

        val tailY = rect.centerY().coerceIn(rect.top + dp(8f), rect.bottom - dp(8f))
        val tailHalfBase = dp(4f)
        val tipY = tailY + dp(1.5f)
        if (pointsRight) {
            val tailFill = Path().apply {
                moveTo(rect.right - dp(1.8f), tailY - tailHalfBase)
                lineTo(rect.right + tailW, tipY)
                lineTo(rect.right - dp(1.8f), tailY + tailHalfBase)
                close()
            }
            canvas.drawPath(tailFill, bgPaint)
            val tailEdge = Path().apply {
                moveTo(rect.right, tailY - tailHalfBase)
                lineTo(rect.right + tailW, tipY)
                lineTo(rect.right, tailY + tailHalfBase)
            }
            canvas.drawPath(tailEdge, strokePaint)
        } else {
            val tailFill = Path().apply {
                moveTo(rect.left + dp(1.8f), tailY - tailHalfBase)
                lineTo(rect.left - tailW, tipY)
                lineTo(rect.left + dp(1.8f), tailY + tailHalfBase)
                close()
            }
            canvas.drawPath(tailFill, bgPaint)
            val tailEdge = Path().apply {
                moveTo(rect.left, tailY - tailHalfBase)
                lineTo(rect.left - tailW, tipY)
                lineTo(rect.left, tailY + tailHalfBase)
            }
            canvas.drawPath(tailEdge, strokePaint)
        }

        canvas.save()
        canvas.translate(rect.left + (bubbleW - layout.width) / 2f, rect.top + padY)
        layout.draw(canvas)
        canvas.restore()
    }

    private fun drawTopSpeechBubble(
        canvas: Canvas,
        text: String,
        typeface: Typeface,
        anchorX: Float,
        widgetW: Float,
        topY: Float,
        bgColor: Int,
        borderColor: Int,
        textColor: Int,
        dp: (Float) -> Float
    ) {
        val padX = dp(7f)
        val padY = dp(4f)
        val maxBubbleW = widgetW - dp(12f)
        val (layout, lineMaxW) = measureSpeechBubble(text, typeface, maxBubbleW, 8.4f, padX, textColor, dp)
        val bubbleW = min(maxBubbleW, max(dp(36f), lineMaxW + padX * 2f))
        val bubbleH = layout.height + padY * 2f
        val tailH = dp(5f)

        val left = (anchorX - bubbleW / 2f).coerceIn(dp(6f), widgetW - bubbleW - dp(6f))
        val rect = RectF(left, topY, left + bubbleW, topY + bubbleH)
        val r = dp(10f)

        val bgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = bgColor }
        val strokePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = borderColor
            style = Paint.Style.STROKE
            strokeWidth = dp(1.2f)
        }
        canvas.drawRoundRect(rect, r, r, bgPaint)
        canvas.drawRoundRect(rect, r, r, strokePaint)

        val tipX = anchorX.coerceIn(rect.left + dp(10f), rect.right - dp(10f))
        val tailFill = Path().apply {
            moveTo(tipX - dp(4f), rect.bottom - dp(1.5f))
            lineTo(tipX, rect.bottom + tailH)
            lineTo(tipX + dp(4f), rect.bottom - dp(1.5f))
            close()
        }
        canvas.drawPath(tailFill, bgPaint)
        val tailEdge = Path().apply {
            moveTo(tipX - dp(4f), rect.bottom)
            lineTo(tipX, rect.bottom + tailH)
            lineTo(tipX + dp(4f), rect.bottom)
        }
        canvas.drawPath(tailEdge, strokePaint)

        canvas.save()
        canvas.translate(rect.left + (bubbleW - layout.width) / 2f, rect.top + padY)
        layout.draw(canvas)
        canvas.restore()
    }

    private fun ellipsize(text: String, paint: TextPaint, maxW: Float): String {
        if (paint.measureText(text) <= maxW) return text
        var end = text.length
        while (end > 1 && paint.measureText("${text.substring(0, end)}…") > maxW) {
            end--
        }
        return "${text.substring(0, max(1, end))}…"
    }

    private fun loadAndRecolorCharacter(
        context: Context,
        sceneKey: String,
        resId: Int,
        avatar: String,
        outfit: OutfitHex
    ): Bitmap? {
        val pieceTargets = if (avatar == "girl") {
            listOf(
                Pair("girl_hijab", outfit.primary),
                Pair("girl_top", outfit.secondary),
                Pair("girl_skirt", outfit.tertiary)
            )
        } else {
            listOf(
                Pair("boy_hoodie", outfit.primary),
                Pair("boy_pants", outfit.secondary)
            )
        }
        return decodeAndApplyMasks(context, sceneKey, resId, pieceTargets)
    }

    private fun loadAndRecolorTogether(
        context: Context,
        sceneKey: String,
        resId: Int,
        boyOutfit: OutfitHex,
        girlOutfit: OutfitHex
    ): Bitmap? {
        val pieceTargets = listOf(
            Pair("boy_hoodie", boyOutfit.primary),
            Pair("boy_pants", boyOutfit.secondary),
            Pair("girl_hijab", girlOutfit.primary),
            Pair("girl_top", girlOutfit.secondary),
            Pair("girl_skirt", girlOutfit.tertiary)
        )
        return decodeAndApplyMasks(context, sceneKey, resId, pieceTargets)
    }

    private fun decodeAndApplyMasks(
        context: Context,
        sceneKey: String,
        resId: Int,
        pieceTargets: List<Pair<String, String>>
    ): Bitmap? {
        val opts = BitmapFactory.Options().apply { inMutable = true }
        val src = BitmapFactory.decodeResource(context.resources, resId, opts) ?: return null
        val active = pieceTargets.mapNotNull { (piece, hex) ->
            parseHexColor(hex)?.let { Pair(piece, it) }
        }
        if (active.isEmpty()) return src

        val w = src.width
        val h = src.height
        val pixels = IntArray(w * h)
        src.getPixels(pixels, 0, w, 0, 0, w, h)

        val hslTmp = FloatArray(3)
        val targetHsl = FloatArray(3)

        for ((piece, targetColor) in active) {
            val maskBmp = loadMaskBitmap(context, "${sceneKey}_${piece}.png", w, h) ?: continue
            val maskPixels = IntArray(w * h)
            maskBmp.getPixels(maskPixels, 0, w, 0, 0, w, h)
            maskBmp.recycle()

            rgbToHsl(
                Color.red(targetColor) / 255f,
                Color.green(targetColor) / 255f,
                Color.blue(targetColor) / 255f,
                targetHsl
            )
            val targetH = targetHsl[0]
            val targetS = targetHsl[1]
            val targetL = targetHsl[2]

            var lumSum = 0f
            var lumCount = 0
            for (i in pixels.indices) {
                val mA = (maskPixels[i] ushr 24) and 0xFF
                val sA = (pixels[i] ushr 24) and 0xFF
                if (mA < 180 || sA < 80) continue
                val px = pixels[i]
                rgbToHsl(
                    Color.red(px) / 255f,
                    Color.green(px) / 255f,
                    Color.blue(px) / 255f,
                    hslTmp
                )
                lumSum += hslTmp[2]
                lumCount++
            }
            if (lumCount == 0) continue
            val midLum = lumSum / lumCount

            for (i in pixels.indices) {
                val mA = (maskPixels[i] ushr 24) and 0xFF
                if (mA <= 2) continue
                val alpha = mA / 255f
                val px = pixels[i]
                val sA = (px ushr 24) and 0xFF
                if (sA < 10) continue

                rgbToHsl(
                    Color.red(px) / 255f,
                    Color.green(px) / 255f,
                    Color.blue(px) / 255f,
                    hslTmp
                )
                val lumDelta = hslTmp[2] - midLum
                val newLum = (targetL + lumDelta * 0.90f).coerceIn(0.06f, 0.96f)
                hslToRgb(targetH, targetS, newLum, hslTmp)

                val tr = (hslTmp[0] * 255f).roundToInt().coerceIn(0, 255)
                val tg = (hslTmp[1] * 255f).roundToInt().coerceIn(0, 255)
                val tb = (hslTmp[2] * 255f).roundToInt().coerceIn(0, 255)

                val nr = (Color.red(px) * (1f - alpha) + tr * alpha).roundToInt().coerceIn(0, 255)
                val ng = (Color.green(px) * (1f - alpha) + tg * alpha).roundToInt().coerceIn(0, 255)
                val nb = (Color.blue(px) * (1f - alpha) + tb * alpha).roundToInt().coerceIn(0, 255)
                pixels[i] = (sA shl 24) or (nr shl 16) or (ng shl 8) or nb
            }
        }

        val editable = if (src.isMutable) src else src.copy(Bitmap.Config.ARGB_8888, true)
        editable.setPixels(pixels, 0, w, 0, 0, w, h)
        return editable
    }

    private fun rgbToHsl(r: Float, g: Float, b: Float, out: FloatArray) {
        val maxC = maxOf(r, g, b)
        val minC = minOf(r, g, b)
        val l = (maxC + minC) / 2f
        if (maxC == minC) {
            out[0] = 0f
            out[1] = 0f
            out[2] = l
            return
        }
        val d = maxC - minC
        val s = if (l > 0.5f) d / (2f - maxC - minC) else d / (maxC + minC)
        val h = when (maxC) {
            r -> (g - b) / d + (if (g < b) 6f else 0f)
            g -> (b - r) / d + 2f
            else -> (r - g) / d + 4f
        }
        out[0] = h * 60f
        out[1] = s
        out[2] = l
    }

    private fun hslToRgb(h: Float, s: Float, l: Float, out: FloatArray) {
        if (s == 0f) {
            out[0] = l
            out[1] = l
            out[2] = l
            return
        }
        fun hue2rgb(p: Float, q: Float, t: Float): Float {
            var tt = t
            if (tt < 0f) tt += 1f
            if (tt > 1f) tt -= 1f
            if (tt < 1f / 6f) return p + (q - p) * 6f * tt
            if (tt < 0.5f) return q
            if (tt < 2f / 3f) return p + (q - p) * (2f / 3f - tt) * 6f
            return p
        }
        val q = if (l < 0.5f) l * (1f + s) else l + s - l * s
        val p = 2f * l - q
        val hn = h / 360f
        out[0] = hue2rgb(p, q, hn + 1f / 3f)
        out[1] = hue2rgb(p, q, hn)
        out[2] = hue2rgb(p, q, hn - 1f / 3f)
    }

    private fun loadMaskBitmap(context: Context, filename: String, reqW: Int, reqH: Int): Bitmap? {
        return try {
            context.assets.open("masks/$filename").use { stream ->
                val bmp = BitmapFactory.decodeStream(stream) ?: return null
                if (bmp.width == reqW && bmp.height == reqH) {
                    bmp
                } else {
                    val scaled = Bitmap.createScaledBitmap(bmp, reqW, reqH, true)
                    bmp.recycle()
                    scaled
                }
            }
        } catch (_: Exception) {
            null
        }
    }

    private fun parseHexColor(raw: String): Int? {
        val clean = raw.trim()
        if (!clean.matches(Regex("^#[0-9A-Fa-f]{6}$"))) return null
        return try {
            Color.parseColor(clean)
        } catch (_: Exception) {
            null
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
