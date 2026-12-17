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
import android.util.TypedValue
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
    private const val MAX_ANIM_FRAME_BYTES = 420_000

    @Volatile
    private var cachedCuteTypeface: Typeface? = null

    data class OutfitHex(
        val primary: String = "",
        val secondary: String = "",
        val tertiary: String = ""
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
        val partnerOutfit: OutfitHex = OutfitHex()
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
            )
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

    fun availabilityColor(availability: String): Int = when (availability) {
        "do_not_disturb" -> Color.parseColor("#E07A8D")
        "reply_later" -> Color.parseColor("#F5C84B")
        "can_call" -> Color.parseColor("#4DD0A1")
        else -> Color.parseColor("#2C7B91")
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
        "hug" -> "• طلب حضن 🫂🤍"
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

    fun bindCommonViews(
        context: Context,
        views: RemoteViews,
        snapshot: WidgetSnapshot,
        isMedium: Boolean,
        options: Bundle? = null
    ) {
        views.setOnClickPendingIntent(R.id.widget_root, launchPendingIntent(context))
        val hasPendingRequest = snapshot.pendingRequest == "hug" || snapshot.pendingRequest == "kiss"
        val canActOnPending = hasPendingRequest && snapshot.pendingRequestId.isNotBlank()
        val showAnimatedMoment = !hasPendingRequest && hasActiveMoment(snapshot)

        if (showAnimatedMoment) {
            views.setViewVisibility(R.id.widget_canvas_img, View.GONE)
            views.setViewVisibility(R.id.widget_request_actions, View.GONE)
            views.setViewVisibility(R.id.widget_anim_flipper, View.VISIBLE)
            views.setViewVisibility(R.id.widget_moment_badge, View.VISIBLE)
            views.setInt(R.id.widget_moment_badge, "setBackgroundResource", momentBadgeBgRes(snapshot))
            views.setTextViewText(R.id.widget_moment_badge, momentBadgeText(snapshot))
            views.setViewVisibility(R.id.widget_btn_dismiss_moment, View.VISIBLE)

            views.setImageViewBitmap(
                R.id.widget_anim_frame_0,
                renderMomentFrameBitmap(context, snapshot, isMedium, options, 0)
            )
            views.setImageViewBitmap(
                R.id.widget_anim_frame_1,
                renderMomentFrameBitmap(context, snapshot, isMedium, options, 1)
            )
            views.setOnClickPendingIntent(
                R.id.widget_btn_dismiss_moment,
                actionDismissPendingIntent(context)
            )
            return
        }

        views.setViewVisibility(R.id.widget_anim_flipper, View.GONE)
        views.setViewVisibility(R.id.widget_btn_dismiss_moment, View.GONE)
        views.setViewVisibility(R.id.widget_canvas_img, View.VISIBLE)
        if (hasPendingRequest) {
            views.setViewVisibility(R.id.widget_moment_badge, View.VISIBLE)
            views.setInt(R.id.widget_moment_badge, "setBackgroundResource", R.drawable.widget_btn_accept_bg)
            views.setTextViewText(
                R.id.widget_moment_badge,
                pendingRequestLabel(
                    snapshot.pendingRequest,
                    snapshot.pendingRequestVariant,
                    snapshot.myAvatar == "girl"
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
            .let { if (it > 40) it else if (isMedium) 260 else 140 }.toFloat()
        val hDp = (if (isLandscape) minH else (if (maxH > 40) maxH else minH))
            .let { if (it > 40) it else 145 }.toFloat()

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

        val out = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(out)
        val tf = cuteTypeface(context)

        // 1. Transparent canvas over @drawable/between_us_widget_bg + starry sky dots
        val starPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.FILL }
        val stars = arrayOf(
            floatArrayOf(0.08f, 0.14f, 1.5f, 170f),
            floatArrayOf(0.24f, 0.09f, 1.1f, 130f),
            floatArrayOf(0.49f, 0.11f, 1.6f, 190f),
            floatArrayOf(0.76f, 0.08f, 1.2f, 150f),
            floatArrayOf(0.92f, 0.17f, 1.5f, 175f),
            floatArrayOf(0.14f, 0.78f, 1.0f, 110f),
            floatArrayOf(0.87f, 0.74f, 1.1f, 125f)
        )
        for (s in stars) {
            starPaint.color = Color.argb(s[3].toInt(), 245, 243, 255)
            canvas.drawCircle(width * s[0], height * s[1], dp(s[2]), starPaint)
        }

        // 2. Reserve top space for native vector-sharp pending badge (@id/widget_moment_badge)
        val pendingLabel = pendingRequestLabel(
            snapshot.pendingRequest,
            snapshot.pendingRequestVariant,
            snapshot.myAvatar == "girl"
        )
        val topOffset = if (pendingLabel.isNotEmpty()) {
            dp(if (isMedium) 36f else 28f)
        } else {
            dp(8f)
        }

        val now = System.currentTimeMillis()
        val hasFreshNote = snapshot.latestNoteText.isNotBlank() &&
            snapshot.latestNoteAtMillis != null &&
            (now - snapshot.latestNoteAtMillis) in 0L..NOTE_BUBBLE_TTL_MS

        // Pre-reserve top clearance on Small widget so top-centered bubble never covers heads.
        var smallBubbleResv = 0f
        if (hasFreshNote && !isMedium) {
            val (smallLayout, _) = measureSpeechBubble(
                text = snapshot.latestNoteText,
                typeface = tf,
                maxBubbleW = width - dp(12f),
                textSizeSp = 8.8f,
                padX = dp(7f),
                dp = ::dp
            )
            smallBubbleResv = smallLayout.height + dp(10f) + dp(5f) + dp(3f)
        }

        // Footer height for names + status + optional sync timestamp + optional interactive buttons
        val actionsReserved = if (reserveActionsSpace) dp(if (isMedium) 44f else 36f) else 0f
        val bottomReserved = dp(if (isMedium) 42f else 22f)
        val contentTop = topOffset + smallBubbleResv
        val availStageH = max(dp(44f), (height - actionsReserved - bottomReserved - dp(6f)) - contentTop)
        val widthCapFactor = if (!isMedium) 0.42f else if (hasFreshNote) 0.34f else 0.40f
        val avatarSize = min(
            availStageH * (if (isMedium) 0.90f else 0.94f),
            width * widthCapFactor
        ).coerceIn(dp(44f), dp(126f))

        // Vertically center the [avatars + footer] block cleanly above optional bottom buttons.
        val usedH = avatarSize + bottomReserved
        val freeY = max(0f, (height - actionsReserved - contentTop - dp(6f)) - usedH)
        val stageTop = contentTop + freeY / 2f
        val stageBottom = stageTop + avatarSize

        // RTL visual parity with HomeScreen: Partner on Left, Me on Right.
        // Give Medium widget slightly wider center sky gap when an active note bubble is visible.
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
            stageBottom - avatarSize * (if (pendingLabel.isNotEmpty()) 0.20f else 0.22f)
        } else {
            avatarCy
        }

        if (togetherKey != null && togetherRes != null && !hasFreshNote) {
            val togetherScale = if (pendingLabel.isNotEmpty()) 0.86f else 0.94f
            val togetherBox = min(availStageH * togetherScale, width * 0.64f).coerceIn(dp(64f), dp(144f))
            val togetherCy = avatarCy - dp(4f)
            drawHalo(canvas, width * 0.5f, togetherCy, togetherBox * 0.58f, "girl")
            val togetherBmp = loadAndRecolorTogether(context, togetherKey, togetherRes, boyOutfit, girlOutfit)
            drawBitmapInBox(canvas, togetherBmp, width * 0.5f, togetherCy, togetherBox)
        } else {
            // 3. Soft radial halos behind characters
            drawHalo(canvas, partnerCx, avatarCy, avatarSize * 0.62f, snapshot.partnerAvatar)
            drawHalo(canvas, myCx, avatarCy, avatarSize * 0.62f, snapshot.myAvatar)

            // 4. Recolored character bitmaps
            val partnerPair = resolveScenePair(snapshot.partnerAvatar, snapshot.partnerActivity, snapshot.partnerMood)
            val myPair = resolveScenePair(snapshot.myAvatar, snapshot.myActivity, snapshot.myMood)

            val partnerBmp = loadAndRecolorCharacter(context, partnerPair.first, partnerPair.second, snapshot.partnerAvatar, snapshot.partnerOutfit)
            val myBmp = loadAndRecolorCharacter(context, myPair.first, myPair.second, snapshot.myAvatar, snapshot.myOutfit)

            drawBitmapInBox(canvas, partnerBmp, partnerCx, avatarCy, avatarSize)
            drawBitmapInBox(canvas, myBmp, myCx, avatarCy, avatarSize)

            // 5. Glowing center heart (lowered cleanly below speech bubble when active)
            val heartCx = width * 0.50f
            val heartGlow = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                shader = RadialGradient(
                    heartCx, heartCy, dp(18f),
                    intArrayOf(Color.argb(120, 150, 129, 217), Color.TRANSPARENT),
                    null,
                    Shader.TileMode.CLAMP
                )
            }
            canvas.drawCircle(heartCx, heartCy, dp(18f), heartGlow)
            drawHeart(canvas, heartCx, heartCy, dp(if (isMedium) 8f else 6.5f), Color.parseColor("#C7B8F5"))
        }

        // 6. Speech bubble tucked into the clear upper-center sky zone beside the sender's head
        if (hasFreshNote) {
            val fromMe = snapshot.latestNoteSender != "partner"
            val bubbleBorder = Color.parseColor(if (fromMe) "#4DA6C0" else "#A996EA")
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
                    borderColor = bubbleBorder,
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
                    borderColor = bubbleBorder,
                    dp = ::dp
                )
            }
        }

        // 7. Names, availability dots, activity·mood labels, sync time
        val namePaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#F5F3FF")
            textSize = dp(if (isMedium) 11.5f else 10f)
            typeface = tf
        }
        drawNameWithDot(canvas, partnerCx, stageBottom + dp(14f), snapshot.partnerName, snapshot.partnerAvailability, namePaint, ::dp)
        drawNameWithDot(canvas, myCx, stageBottom + dp(14f), snapshot.myName, snapshot.myAvailability, namePaint, ::dp)

        if (isMedium) {
            val statusPaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
                color = Color.parseColor("#D5D1EC")
                textSize = dp(9.5f)
                typeface = tf
                textAlign = Paint.Align.CENTER
            }
            val pStatus = "${activityLabel(snapshot.partnerActivity, snapshot.partnerAvatar)} · ${moodLabel(snapshot.partnerMood, snapshot.partnerAvatar)}"
            val mStatus = "${activityLabel(snapshot.myActivity, snapshot.myAvatar)} · ${moodLabel(snapshot.myMood, snapshot.myAvatar)}"
            val statusMaxW = min(width * 0.42f, (min(partnerCx, width - myCx) - dp(6f)) * 2f)
            canvas.drawText(ellipsize(pStatus, statusPaint, statusMaxW), partnerCx, stageBottom + dp(24f), statusPaint)
            canvas.drawText(ellipsize(mStatus, statusPaint, statusMaxW), myCx, stageBottom + dp(24f), statusPaint)

            val (syncText, stale) = formatSyncLabel(snapshot.lastSyncAtMillis)
            val syncPaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
                color = if (stale) Color.parseColor("#F5C84B") else Color.argb(190, 213, 209, 236)
                textSize = dp(8.5f)
                typeface = tf
                textAlign = Paint.Align.CENTER
            }
            val syncY = min(height - actionsReserved - dp(5f), stageBottom + dp(37f))
            canvas.drawText(if (stale) "• $syncText" else syncText, width * 0.5f, syncY, syncPaint)
        }

        return out
    }

    private fun momentBadgeBgRes(snapshot: WidgetSnapshot): Int = when {
        snapshot.activeMomentStatus == "rejected" -> R.drawable.widget_badge_slate_bg
        snapshot.activeMomentType == "cheer_up" -> R.drawable.widget_badge_teal_bg
        else -> R.drawable.widget_btn_accept_bg
    }

    private fun momentBadgeText(snapshot: WidgetSnapshot): String {
        val isGirl = snapshot.myAvatar == "girl"
        return when {
            snapshot.activeMomentType == "hug" && snapshot.activeMomentStatus == "accepted" ->
                "حضن دافي بينّا 🫂🤍"
            snapshot.activeMomentType == "kiss" && snapshot.activeMomentStatus == "accepted" ->
                if (snapshot.activeMomentVariant == "head") "بوسة على الراس 💋🤍" else "بوسة على الخد 💋🤍"
            snapshot.activeMomentStatus == "rejected" ->
                "مش دلوقتي، بس لسه بينّا 🤍"
            snapshot.activeMomentType == "cheer_up" ->
                if (isGirl) "فرفشي ✨ أنا جنبك" else "فرفش ✨ أنا جنبك"
            snapshot.activeMomentType == "im_here" ->
                "أنا هنا جنبك 🤍"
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
        val out = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(out)

        val idx = frameIndex.coerceIn(0, 1)
        val pulse = floatArrayOf(0.96f, 1.03f)[idx]
        val glowAlpha = intArrayOf(105, 178)[idx]
        val bobY = floatArrayOf(dp(3.0f), -dp(3.5f))[idx]

        // Subtle starry sky dots for visual continuity with normal widget
        val starPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.FILL }
        val stars = arrayOf(
            floatArrayOf(0.09f, 0.15f, 1.4f, 160f),
            floatArrayOf(0.27f, 0.09f, 1.1f, 125f),
            floatArrayOf(0.73f, 0.10f, 1.2f, 140f),
            floatArrayOf(0.14f, 0.79f, 1.0f, 110f),
            floatArrayOf(0.86f, 0.76f, 1.1f, 120f)
        )
        for (s in stars) {
            starPaint.color = Color.argb(s[3].toInt(), 245, 243, 255)
            canvas.drawCircle(width * s[0], height * s[1], dp(s[2]), starPaint)
        }

        // Native TextView (@id/widget_moment_badge) renders vector-sharp Arabic badge above stageTop
        val stageTop = dp(if (isMedium) 38f else 30f)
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
        val auraPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            val auraRgb = if (snapshot.activeMomentStatus == "rejected") {
                Color.rgb(122, 134, 188)
            } else {
                Color.rgb(150, 129, 217)
            }
            shader = RadialGradient(
                width * 0.5f,
                stageCy,
                max(10f, auraRadius),
                intArrayOf(
                    Color.argb(glowAlpha, Color.red(auraRgb), Color.green(auraRgb), Color.blue(auraRgb)),
                    Color.TRANSPARENT
                ),
                floatArrayOf(0.25f, 1.0f),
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
            drawBitmapInBox(canvas, gestureBmp, width * 0.5f, stageCy + bobY * 0.4f, boxSize)

            // Animated rising hearts / sparkles around gesture scene
            if (snapshot.activeMomentStatus == "accepted") {
                val heartColor = if (frameIndex == 1) Color.parseColor("#F5C84B") else Color.parseColor("#E89AB8")
                drawHeart(canvas, width * 0.22f, stageCy - dp(18f) + bobY, dp(6.5f) * pulse, heartColor)
                drawHeart(canvas, width * 0.78f, stageCy - dp(14f) - bobY, dp(6f) * pulse, Color.parseColor("#C7B8F5"))
                drawSparkle(canvas, width * 0.17f, stageCy + dp(12f) - bobY, dp(4.5f), Color.parseColor("#F5C84B"))
                drawSparkle(canvas, width * 0.83f, stageCy + dp(10f) + bobY, dp(4.5f), Color.parseColor("#F5C84B"))
            } else {
                drawHeart(canvas, width * 0.5f, stageTop + dp(10f) + bobY, dp(5.5f), Color.parseColor("#A996EA"))
            }
        } else {
            // Warm interactions (cheer_up, im_here, thinking_of_you, good_night): animate both characters
            val partnerPair = resolveScenePair(snapshot.partnerAvatar, snapshot.partnerActivity, snapshot.partnerMood)
            val myPair = resolveScenePair(snapshot.myAvatar, snapshot.myActivity, snapshot.myMood)
            val partnerBmp = loadAndRecolorCharacter(context, partnerPair.first, partnerPair.second, snapshot.partnerAvatar, snapshot.partnerOutfit)
            val myBmp = loadAndRecolorCharacter(context, myPair.first, myPair.second, snapshot.myAvatar, snapshot.myOutfit)

            val avatarSize = min(availH * 0.92f, width * 0.38f).coerceIn(dp(44f), dp(116f))
            val partnerCx = width * 0.30f
            val myCx = width * 0.70f
            drawHalo(canvas, partnerCx, stageCy, avatarSize * 0.60f * pulse, snapshot.partnerAvatar)
            drawHalo(canvas, myCx, stageCy, avatarSize * 0.60f * pulse, snapshot.myAvatar)
            drawBitmapInBox(canvas, partnerBmp, partnerCx, stageCy + bobY * 0.35f, avatarSize)
            drawBitmapInBox(canvas, myBmp, myCx, stageCy - bobY * 0.35f, avatarSize)

            val accent = when (snapshot.activeMomentType) {
                "cheer_up", "good_night" -> Color.parseColor("#F5C84B")
                else -> Color.parseColor("#C7B8F5")
            }
            drawHeart(canvas, width * 0.5f, stageCy, dp(8.5f) * pulse, accent)
            drawSparkle(canvas, width * 0.14f, stageCy - dp(16f) + bobY, dp(5f) * pulse, Color.parseColor("#F5C84B"))
            drawSparkle(canvas, width * 0.86f, stageCy - dp(16f) - bobY, dp(5f) * pulse, Color.parseColor("#F5C84B"))
            drawSparkle(canvas, width * 0.50f, stageTop + dp(10f) - bobY, dp(4.5f), accent)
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

    private fun drawHalo(canvas: Canvas, cx: Float, cy: Float, radius: Float, avatar: String) {
        val color = if (avatar == "girl") Color.parseColor("#9681D9") else Color.parseColor("#3365CA")
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = RadialGradient(
                cx, cy, radius,
                intArrayOf(
                    Color.argb(82, Color.red(color), Color.green(color), Color.blue(color)),
                    Color.TRANSPARENT
                ),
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
        paint: TextPaint,
        dp: (Float) -> Float
    ) {
        val label = ellipsize(name, paint, dp(88f))
        val textW = paint.measureText(label)
        val dotR = dp(3.2f)
        val gap = dp(4f)
        val totalW = textW + gap + dotR * 2f
        val startX = cx - totalW / 2f

        val dotPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = availabilityColor(availability)
        }
        val fm = paint.fontMetrics
        val midY = baselineY + (fm.ascent + fm.descent) / 2f
        canvas.drawCircle(startX + dotR, midY, dotR, dotPaint)
        paint.textAlign = Paint.Align.LEFT
        canvas.drawText(label, startX + dotR * 2f + gap, baselineY, paint)
    }

    private fun measureSpeechBubble(
        text: String,
        typeface: Typeface,
        maxBubbleW: Float,
        textSizeSp: Float,
        padX: Float,
        dp: (Float) -> Float
    ): Pair<StaticLayout, Float> {
        val textPaint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#F5F3FF")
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
        borderColor: Int,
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
                borderColor = borderColor,
                dp = dp
            )
            return
        }

        val padX = dp(7f)
        val padY = dp(4f)
        val maxBubbleW = min(availW, dp(136f))
        val (layout, lineMaxW) = measureSpeechBubble(text, typeface, maxBubbleW, 8.8f, padX, dp)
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
        val r = dp(9f)

        val bgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#E6102B54")
        }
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
        borderColor: Int,
        dp: (Float) -> Float
    ) {
        val padX = dp(7f)
        val padY = dp(4f)
        val maxBubbleW = widgetW - dp(12f)
        val (layout, lineMaxW) = measureSpeechBubble(text, typeface, maxBubbleW, 8.8f, padX, dp)
        val bubbleW = min(maxBubbleW, max(dp(36f), lineMaxW + padX * 2f))
        val bubbleH = layout.height + padY * 2f
        val tailH = dp(5f)

        val left = (anchorX - bubbleW / 2f).coerceIn(dp(6f), widgetW - bubbleW - dp(6f))
        val rect = RectF(left, topY, left + bubbleW, topY + bubbleH)
        val r = dp(9f)

        val bgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#E6102B54")
        }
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
