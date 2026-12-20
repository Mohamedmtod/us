package com.betweenus.between_us

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.graphics.Color
import android.os.Bundle
import android.util.TypedValue
import android.view.Gravity
import android.widget.FrameLayout
import android.widget.RemoteViews
import com.betweenus.between_us.widget.BetweenUsWidgetHelper
import es.antonborri.home_widget.HomeWidgetPlugin
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone

/**
 * DEBUG-ONLY activity that hosts the REAL production `RemoteViews` built by
 * [BetweenUsWidgetHelper.bindCommonViews] at exact launcher dp sizes so every
 * theme/size/state can be screenshot-verified on the emulator.
 * Excluded automatically from release builds (`src/debug`).
 */
class WidgetPreviewActivity : Activity() {
    private data class PaletteHex(
        val bgTop: String,
        val bgMid: String,
        val bgBottom: String,
        val glass: String,
        val border: String,
        val textPrimary: String,
        val textSecondary: String,
        val accent: String,
        val onAccent: String,
        val accentOnSurface: String,
        val heart: String,
        val bubbleBg: String,
        val bubbleMe: String,
        val bubblePartner: String,
        val pillBg: String,
        val availAvailable: String,
        val availCanCall: String,
        val availReplyLater: String,
        val availDnd: String,
        val star: String,
        val isLight: Boolean
    )

    private val palettes = mapOf(
        "dark" to PaletteHex("#082674", "#0C3565", "#0F4456", "#0F4456", "#9681D9", "#F5F3FF", "#D5D1EC", "#9681D9", "#1B1438", "#D7CBFB", "#D7CBFB", "#102854", "#6EB0C2", "#9681D9", "#082674", "#73A8BA", "#4DD0A1", "#FFD54F", "#F08FA1", "#F5F3FF", false),
        "modern_twilight" to PaletteHex("#061338", "#0A173E", "#0D1B44", "#13214E", "#9681D9", "#F5F3FF", "#D5D1EC", "#A794F0", "#1B1438", "#E2D9FF", "#E2D9FF", "#152456", "#73A8BA", "#A794F0", "#061338", "#73A8BA", "#4DD0A1", "#FFD54F", "#F08FA1", "#F5F3FF", false),
        "royal_navy" to PaletteHex("#07142E", "#0B1D3E", "#0F254E", "#142D5C", "#E8C47C", "#F5F7FF", "#D0D9F2", "#E8C47C", "#07142E", "#F5DFA8", "#F5DFA8", "#0D2044", "#77ABB8", "#E8C47C", "#07142E", "#77ABB8", "#4DD0A1", "#FFD54F", "#F28B9F", "#F5F7FF", false),
        "ocean_night" to PaletteHex("#071B36", "#0A2546", "#0C2E56", "#113763", "#7CC6FE", "#F0F8FF", "#C8E0F4", "#7CC6FE", "#071B36", "#B3E0FF", "#B3E0FF", "#0B2547", "#76AABF", "#7CC6FE", "#071B36", "#76AABF", "#4DD0A1", "#FFD54F", "#F28B9F", "#F0F8FF", false),
        "velvet_rose" to PaletteHex("#1D0E1B", "#281223", "#32152A", "#3A1B32", "#E8A0B8", "#FFF5F8", "#E5C7D3", "#E8A0B8", "#1D0E1B", "#F5C6D6", "#F5C6D6", "#271223", "#7FD1C8", "#E8A0B8", "#1D0E1B", "#7FD1C8", "#5CE0B2", "#FFD54F", "#FF7A59", "#FFF5F8", false),
        "mocha_night" to PaletteHex("#1B1310", "#241914", "#2C1E18", "#36251E", "#E6B07B", "#FFF7F0", "#E5D2C5", "#E6B07B", "#1B1310", "#F7D6B2", "#F7D6B2", "#241914", "#7FD1C8", "#E6B07B", "#1B1310", "#7FD1C8", "#5CE0B2", "#FFD54F", "#F27D94", "#FFF7F0", false),
        "azure_breeze" to PaletteHex("#EAF3FC", "#E2EEFA", "#D9E8F8", "#FAFCFF", "#C2D7F0", "#0E1F3D", "#3A4F73", "#133C7A", "#FAFCFF", "#103368", "#133C7A", "#FAFCFF", "#2C7B91", "#133C7A", "#EAF3FC", "#2C7B91", "#147A58", "#9A5B00", "#B33245", "", true),
        "light" to PaletteHex("#F6F4FC", "#EAE4F8", "#DFD7F4", "#FFFFFF", "#D6CFF2", "#1B1438", "#4A4268", "#463181", "#FFFFFF", "#463181", "#463181", "#FFFFFF", "#2C7B91", "#463181", "#F6F4FC", "#2C7B91", "#147A58", "#9A5B00", "#A83250", "", true),
        "warm_ivory" to PaletteHex("#FAF4EE", "#F6ECE3", "#F1E3D8", "#FFFDFB", "#E2CFC4", "#24161A", "#5F4A50", "#8C3B55", "#FFFDFB", "#7A2F48", "#8C3B55", "#FFFDFB", "#2C7B91", "#8C3B55", "#FAF4EE", "#2C7B91", "#147A58", "#9A5B00", "#C93B2B", "", true),
        "sage_morning" to PaletteHex("#DEE9D8", "#D7E3CF", "#CFDDC6", "#F7FBF3", "#BDD0B4", "#152419", "#3F5445", "#3F6B4A", "#F7FBF3", "#2E5438", "#3F6B4A", "#F7FBF3", "#1F6E8C", "#3F6B4A", "#DEE9D8", "#1F6E8C", "#136F78", "#8F5400", "#B33245", "", true),
        "peach_glow" to PaletteHex("#FDF1EA", "#FAE8DE", "#F7DFD2", "#FFFBF8", "#EBCBC0", "#291714", "#634843", "#9E3B2C", "#FFFBF8", "#873023", "#9E3B2C", "#FFFBF8", "#2C7B91", "#9E3B2C", "#FDF1EA", "#2C7B91", "#147A58", "#9A5B00", "#B01E5B", "", true)
    )

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val size = intent.getStringExtra("size") ?: "medium"
        val theme = intent.getStringExtra("theme") ?: "dark"
        val state = intent.getStringExtra("state") ?: "idle"
        val isMedium = size != "small"

        val pal = palettes[theme] ?: palettes["dark"]!!
        val prefs = HomeWidgetPlugin.getData(this)
        val nowMs = System.currentTimeMillis()
        val isoFuture = formatIso(nowMs + 45 * 60_000L)
        val isoRecent = formatIso(nowMs - 2 * 60_000L)
        val isoStale = formatIso(nowMs - 9 * 3600_000L)
        val isoMomentExp = formatIso(nowMs + 3 * 60_000L)

        val ed = prefs.edit()
            .putString("my_name", "Mohamed")
            .putString("my_avatar_type", "boy")
            .putString("my_activity", if (state == "together") "studying" else "relaxing")
            .putString("my_mood", if (state == "together") "normal" else "happy")
            .putString("my_availability", "can_call")
            .putString("my_activity_expires_at", if (state == "idle") isoFuture else "")
            .putString("partner_name", "Tasbeeh")
            .putString("partner_avatar_type", "girl")
            .putString("partner_activity", "studying")
            .putString("partner_mood", "calm")
            .putString("partner_availability", "available")
            .putString("partner_activity_expires_at", isoFuture)
            .putString("last_sync_at", if (state == "stale") isoStale else isoRecent)
            .putString("pending_request", "")
            .putString("pending_request_id", "")
            .putString("pending_request_variant", "")
            .putString("active_moment_type", "")
            .putString("active_moment_variant", "")
            .putString("active_moment_status", "")
            .putString("active_moment_expires_at", "")
            .putString("active_moment_requester", "")
            .putString("latest_note_text", "")
            .putString("latest_note_sender", "")
            .putString("latest_note_at", "")
            .putString("widget_show_note", if (state == "minimal") "0" else "1")
            .putString("widget_show_availability", if (state == "minimal") "0" else "1")
            .putString("widget_show_labels", if (state == "minimal") "0" else "1")
            .putString("widget_show_sync", if (state == "minimal") "0" else "1")
            .putString("widget_anim_enabled", "1")
            .putString("wt_bg_top", pal.bgTop)
            .putString("wt_bg_mid", pal.bgMid)
            .putString("wt_bg_bottom", pal.bgBottom)
            .putString("wt_glass", pal.glass)
            .putString("wt_border", pal.border)
            .putString("wt_text_primary", pal.textPrimary)
            .putString("wt_text_secondary", pal.textSecondary)
            .putString("wt_accent", pal.accent)
            .putString("wt_on_accent", pal.onAccent)
            .putString("wt_accent_on_surface", pal.accentOnSurface)
            .putString("wt_heart", pal.heart)
            .putString("wt_halo_boy", "#3365CA")
            .putString("wt_halo_girl", "#9681D9")
            .putString("wt_bubble_bg", pal.bubbleBg)
            .putString("wt_bubble_me", pal.bubbleMe)
            .putString("wt_bubble_partner", pal.bubblePartner)
            .putString("wt_pill_bg", pal.pillBg)
            .putString("wt_avail_available", pal.availAvailable)
            .putString("wt_avail_can_call", pal.availCanCall)
            .putString("wt_avail_reply_later", pal.availReplyLater)
            .putString("wt_avail_do_not_disturb", pal.availDnd)
            .putString("wt_star", pal.star)
            .putString("wt_glow", pal.accent)
            .putString("wt_is_light", if (pal.isLight) "1" else "0")

        when (state) {
            "note" -> ed
                .putString("latest_note_text", "وحشتيني 🤍")
                .putString("latest_note_sender", "me")
                .putString("latest_note_at", isoRecent)
            "pending_hug" -> ed
                .putString("pending_request", "hug")
                .putString("pending_request_id", "preview-hug-1")
            "pending_kiss" -> ed
                .putString("pending_request", "kiss")
                .putString("pending_request_id", "preview-kiss-1")
                .putString("pending_request_variant", "cheek")
            "anim_hug" -> ed
                .putString("active_moment_type", "hug")
                .putString("active_moment_status", "accepted")
                .putString("active_moment_expires_at", isoMomentExp)
                .putString("active_moment_requester", "girl")
            "anim_kiss_girl" -> ed
                .putString("active_moment_type", "kiss")
                .putString("active_moment_variant", "cheek")
                .putString("active_moment_status", "accepted")
                .putString("active_moment_expires_at", isoMomentExp)
                .putString("active_moment_requester", "boy")
            "anim_rejected" -> ed
                .putString("active_moment_type", "hug")
                .putString("active_moment_status", "rejected")
                .putString("active_moment_expires_at", isoMomentExp)
                .putString("active_moment_requester", "girl")
        }
        ed.commit()

        val wDp = if (isMedium) 320 else 156
        val hDp = if (isMedium) 168 else 156
        val options = Bundle().apply {
            putInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, wDp)
            putInt(AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH, wDp)
            putInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, hDp)
            putInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, hDp)
        }
        val layoutId = if (isMedium) R.layout.between_us_widget_medium else R.layout.between_us_widget_small
        val rv = RemoteViews(packageName, layoutId)
        val snapshot = BetweenUsWidgetHelper.readSnapshot(this)
        BetweenUsWidgetHelper.bindCommonViews(this, rv, snapshot, isMedium, options)

        val root = FrameLayout(this).apply {
            setBackgroundColor(if (pal.isLight) Color.parseColor("#E8ECEF") else Color.parseColor("#0D0F14"))
        }
        val host = FrameLayout(this)
        val applied = rv.apply(this, host)
        val wPx = TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, wDp.toFloat(), resources.displayMetrics).toInt()
        val hPx = TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, hDp.toFloat(), resources.displayMetrics).toInt()
        host.addView(applied, FrameLayout.LayoutParams(wPx, hPx))
        root.addView(host, FrameLayout.LayoutParams(wPx, hPx, Gravity.CENTER))
        setContentView(root)
    }

    private fun formatIso(ms: Long): String {
        val sdf = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'", Locale.US).apply {
            timeZone = TimeZone.getTimeZone("UTC")
        }
        return sdf.format(Date(ms))
    }
}
