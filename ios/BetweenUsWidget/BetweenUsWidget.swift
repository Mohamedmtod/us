import WidgetKit
import SwiftUI

private let appGroupId = "group.com.betweenus.betweenUs"

// MARK: - 11-Theme Dynamic Palette (ADR-ENV-28; Modern Twilight fallback)

struct WidgetPalette {
    let bgTop: Color
    let bgMid: Color
    let bgBottom: Color
    let glass: Color
    let border: Color
    let textPrimary: Color
    let textSecondary: Color
    let accent: Color
    let onAccent: Color
    let accentOnSurface: Color
    let heart: Color
    let haloBoy: Color
    let haloGirl: Color
    let bubbleBg: Color
    let bubbleMe: Color
    let bubblePartner: Color
    let pillBg: Color
    let availAvailable: Color
    let availCanCall: Color
    let availReplyLater: Color
    let availDnd: Color
    let star: Color?
    let glow: Color
    let isLight: Bool

    static let twilightFallback = WidgetPalette(
        bgTop: Color(hex: 0x082674),
        bgMid: Color(hex: 0x13347C),
        bgBottom: Color(hex: 0x0F4456),
        glass: Color(hex: 0x1A2E66),
        border: Color(hex: 0x4A63A8),
        textPrimary: Color(hex: 0xF5F3FF),
        textSecondary: Color(hex: 0xC5CAE8),
        accent: Color(hex: 0xA8B6FF),
        onAccent: Color(hex: 0x081640),
        accentOnSurface: Color(hex: 0xB8C5FF),
        heart: Color(hex: 0xB8C5FF),
        haloBoy: Color(hex: 0x4A88D9),
        haloGirl: Color(hex: 0xA78BFA),
        bubbleBg: Color(hex: 0x142A63),
        bubbleMe: Color(hex: 0x4DD0A1),
        bubblePartner: Color(hex: 0xA8B6FF),
        pillBg: Color(hex: 0x1C356E),
        availAvailable: Color(hex: 0x4DD0A1),
        availCanCall: Color(hex: 0x5CC8FF),
        availReplyLater: Color(hex: 0xF6C94C),
        availDnd: Color(hex: 0xE07A8D),
        star: Color(hex: 0xF5F3FF),
        glow: Color(hex: 0xA8B6FF),
        isLight: false
    )

    static func from(defaults: UserDefaults?) -> WidgetPalette {
        let fb = twilightFallback
        let isLight = defaults?.string(forKey: "wt_is_light") == "1"
        let starRaw = defaults?.string(forKey: "wt_star")?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let starColor: Color? = (isLight || starRaw.isEmpty) ? nil : Color(hexString: starRaw, fallback: Color(hex: 0xF5F3FF))

        func col(_ key: String, _ fallback: Color) -> Color {
            Color(hexString: defaults?.string(forKey: key), fallback: fallback)
        }

        return WidgetPalette(
            bgTop: col("wt_bg_top", fb.bgTop),
            bgMid: col("wt_bg_mid", fb.bgMid),
            bgBottom: col("wt_bg_bottom", fb.bgBottom),
            glass: col("wt_glass", fb.glass),
            border: col("wt_border", fb.border),
            textPrimary: col("wt_text_primary", fb.textPrimary),
            textSecondary: col("wt_text_secondary", fb.textSecondary),
            accent: col("wt_accent", fb.accent),
            onAccent: col("wt_on_accent", fb.onAccent),
            accentOnSurface: col("wt_accent_on_surface", fb.accentOnSurface),
            heart: col("wt_heart", fb.heart),
            haloBoy: col("wt_halo_boy", fb.haloBoy),
            haloGirl: col("wt_halo_girl", fb.haloGirl),
            bubbleBg: col("wt_bubble_bg", fb.bubbleBg),
            bubbleMe: col("wt_bubble_me", fb.bubbleMe),
            bubblePartner: col("wt_bubble_partner", fb.bubblePartner),
            pillBg: col("wt_pill_bg", fb.pillBg),
            availAvailable: col("wt_avail_available", fb.availAvailable),
            availCanCall: col("wt_avail_can_call", fb.availCanCall),
            availReplyLater: col("wt_avail_reply_later", fb.availReplyLater),
            availDnd: col("wt_avail_do_not_disturb", fb.availDnd),
            star: starColor,
            glow: col("wt_glow", fb.glow),
            isLight: isLight
        )
    }

    func availabilityColor(_ id: String) -> Color {
        switch id {
        case "do_not_disturb": return availDnd
        case "reply_later": return availReplyLater
        case "can_call": return availCanCall
        default: return availAvailable
        }
    }
}

// MARK: - Timeline Entry

struct BetweenUsEntry: TimelineEntry {
    let date: Date
    let myName: String
    let myAvatar: String
    let myActivity: String
    let myMood: String
    let myAvailability: String
    let mySceneKey: String
    let partnerName: String
    let partnerAvatar: String
    let partnerActivity: String
    let partnerMood: String
    let partnerAvailability: String
    let partnerSceneKey: String
    let lastSyncAt: Date?
    let pendingRequest: String
    let pendingRequestVariant: String
    let activeMomentType: String
    let activeMomentVariant: String
    let activeMomentStatus: String
    let activeMomentExpiresAt: Date?
    let activeMomentRequester: String
    let latestNoteText: String
    let latestNoteSender: String
    let latestNoteAt: Date?
    let showNote: Bool
    let showAvailability: Bool
    let showLabels: Bool
    let showSync: Bool
    let palette: WidgetPalette

    var isStale: Bool {
        guard let lastSyncAt else { return false }
        return date.timeIntervalSince(lastSyncAt) > 6 * 3600
    }

    var hasActiveMoment: Bool {
        guard !activeMomentType.isEmpty, let expiresAt = activeMomentExpiresAt else {
            return false
        }
        return date < expiresAt
    }

    var hasFreshNote: Bool {
        guard showNote, !latestNoteText.isEmpty else { return false }
        guard let noteAt = latestNoteAt else { return true }
        return date.timeIntervalSince(noteAt) <= 6 * 3600
    }
}

// MARK: - Timeline Provider

struct BetweenUsProvider: TimelineProvider {
    func placeholder(in context: Context) -> BetweenUsEntry {
        BetweenUsEntry(
            date: Date(),
            myName: "محمد",
            myAvatar: "boy",
            myActivity: "relaxing",
            myMood: "normal",
            myAvailability: "available",
            mySceneKey: "boy_relaxing_happy",
            partnerName: "تسبيح",
            partnerAvatar: "girl",
            partnerActivity: "relaxing",
            partnerMood: "normal",
            partnerAvailability: "available",
            partnerSceneKey: "girl_relaxing_happy",
            lastSyncAt: Date(),
            pendingRequest: "",
            pendingRequestVariant: "",
            activeMomentType: "",
            activeMomentVariant: "",
            activeMomentStatus: "",
            activeMomentExpiresAt: nil,
            activeMomentRequester: "",
            latestNoteText: "",
            latestNoteSender: "",
            latestNoteAt: nil,
            showNote: true,
            showAvailability: true,
            showLabels: true,
            showSync: true,
            palette: .twilightFallback
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (BetweenUsEntry) -> Void) {
        completion(buildEntry(at: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<BetweenUsEntry>) -> Void) {
        let now = Date()
        let currentEntry = buildEntry(at: now)
        var entries: [BetweenUsEntry] = [currentEntry]

        let defaults = UserDefaults(suiteName: appGroupId)
        let expiryDates = [
            parseIsoDate(defaults?.string(forKey: "my_activity_expires_at")),
            parseIsoDate(defaults?.string(forKey: "partner_activity_expires_at")),
            parseIsoDate(defaults?.string(forKey: "active_moment_expires_at")),
        ]
        .compactMap { $0 }
        .filter { $0 > now }
        .sorted()

        for expiryDate in expiryDates {
            entries.append(buildEntry(at: expiryDate.addingTimeInterval(1)))
        }

        let nextRefresh = expiryDates.first?.addingTimeInterval(1)
            ?? Calendar.current.date(byAdding: .minute, value: 30, to: now)
            ?? now.addingTimeInterval(1800)

        completion(Timeline(entries: entries, policy: .after(nextRefresh)))
    }

    private func buildEntry(at date: Date) -> BetweenUsEntry {
        let defaults = UserDefaults(suiteName: appGroupId)

        let myRawActivity = nonEmpty(defaults?.string(forKey: "my_activity"), fallback: "relaxing")
        let myExpiresAt = parseIsoDate(defaults?.string(forKey: "my_activity_expires_at"))
        let myExpired = myExpiresAt.map { date > $0 } ?? false
        let myEffective = myExpired ? "relaxing" : myRawActivity

        let partnerRawActivity = nonEmpty(defaults?.string(forKey: "partner_activity"), fallback: "relaxing")
        let partnerExpiresAt = parseIsoDate(defaults?.string(forKey: "partner_activity_expires_at"))
        let partnerExpired = partnerExpiresAt.map { date > $0 } ?? false
        let partnerEffective = partnerExpired ? "relaxing" : partnerRawActivity

        let mySceneRaw = myExpired ? "" : (defaults?.string(forKey: "my_scene_key")?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "")
        let partnerSceneRaw = partnerExpired ? "" : (defaults?.string(forKey: "partner_scene_key")?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "")

        return BetweenUsEntry(
            date: date,
            myName: nonEmpty(defaults?.string(forKey: "my_name"), fallback: "محمد"),
            myAvatar: nonEmpty(defaults?.string(forKey: "my_avatar_type"), fallback: "boy"),
            myActivity: myEffective,
            myMood: nonEmpty(defaults?.string(forKey: "my_mood"), fallback: "normal"),
            myAvailability: nonEmpty(defaults?.string(forKey: "my_availability"), fallback: "available"),
            mySceneKey: mySceneRaw,
            partnerName: nonEmpty(defaults?.string(forKey: "partner_name"), fallback: "تسبيح"),
            partnerAvatar: nonEmpty(defaults?.string(forKey: "partner_avatar_type"), fallback: "girl"),
            partnerActivity: partnerEffective,
            partnerMood: nonEmpty(defaults?.string(forKey: "partner_mood"), fallback: "normal"),
            partnerAvailability: nonEmpty(defaults?.string(forKey: "partner_availability"), fallback: "available"),
            partnerSceneKey: partnerSceneRaw,
            lastSyncAt: parseIsoDate(defaults?.string(forKey: "last_sync_at")),
            pendingRequest: trimmed(defaults?.string(forKey: "pending_request")),
            pendingRequestVariant: trimmed(defaults?.string(forKey: "pending_request_variant")),
            activeMomentType: trimmed(defaults?.string(forKey: "active_moment_type")),
            activeMomentVariant: trimmed(defaults?.string(forKey: "active_moment_variant")),
            activeMomentStatus: trimmed(defaults?.string(forKey: "active_moment_status")),
            activeMomentExpiresAt: parseIsoDate(defaults?.string(forKey: "active_moment_expires_at")),
            activeMomentRequester: trimmed(defaults?.string(forKey: "active_moment_requester")),
            latestNoteText: trimmed(defaults?.string(forKey: "latest_note_text")),
            latestNoteSender: trimmed(defaults?.string(forKey: "latest_note_sender")),
            latestNoteAt: parseIsoDate(defaults?.string(forKey: "latest_note_at")),
            showNote: defaults?.string(forKey: "widget_show_note") != "0",
            showAvailability: defaults?.string(forKey: "widget_show_availability") != "0",
            showLabels: defaults?.string(forKey: "widget_show_labels") != "0",
            showSync: defaults?.string(forKey: "widget_show_sync") != "0",
            palette: WidgetPalette.from(defaults: defaults)
        )
    }

    private func trimmed(_ value: String?) -> String {
        value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }

    private func nonEmpty(_ value: String?, fallback: String) -> String {
        let t = trimmed(value)
        return t.isEmpty ? fallback : t
    }

    private func parseIsoDate(_ raw: String?) -> Date? {
        guard let raw, !raw.isEmpty else { return nil }
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let parsed = formatter.date(from: raw) {
            return parsed
        }
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: raw)
    }
}

// MARK: - Widget View

struct BetweenUsWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    var entry: BetweenUsProvider.Entry

    private var palette: WidgetPalette { entry.palette }

    var body: some View {
        ZStack {
            if !palette.isLight, let star = palette.star {
                starDots(color: star)
            }

            if entry.hasActiveMoment {
                activeMomentView
            } else {
                standardView
            }
        }
        .padding(family == .systemSmall ? 10 : 12)
        .environment(\.layoutDirection, .rightToLeft)
        .widgetURL(URL(string: "betweenus://home"))
        .applyWidgetBackground(palette: palette)
    }

    // MARK: Priority 1 — Active Moment

    @ViewBuilder
    private var activeMomentView: some View {
        VStack(spacing: 6) {
            Image(resolveTogetherAsset())
                .resizable()
                .scaledToFit()
                .frame(maxHeight: family == .systemSmall ? 88 : 96)

            Text(activeMomentLabel())
                .font(.system(size: family == .systemSmall ? 11 : 12, weight: .bold))
                .foregroundColor(palette.onAccent)
                .lineLimit(1)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Capsule().fill(palette.accent))
        }
    }

    // MARK: Priorities 2 & 3 + Idle

    @ViewBuilder
    private var standardView: some View {
        VStack(spacing: family == .systemSmall ? 5 : 6) {
            if !entry.pendingRequest.isEmpty {
                pendingBanner
            } else if family != .systemSmall && entry.hasFreshNote {
                noteBubble
            }

            HStack(spacing: family == .systemSmall ? 6 : 12) {
                characterSlot(
                    name: entry.partnerName,
                    avatar: entry.partnerAvatar,
                    activity: entry.partnerActivity,
                    mood: entry.partnerMood,
                    availability: entry.partnerAvailability,
                    sceneKey: entry.partnerSceneKey,
                    halo: entry.partnerAvatar == "girl" ? palette.haloGirl : palette.haloBoy
                )

                Image(systemName: "heart.fill")
                    .font(.system(size: family == .systemSmall ? 10 : 13))
                    .foregroundColor(palette.heart)

                characterSlot(
                    name: entry.myName,
                    avatar: entry.myAvatar,
                    activity: entry.myActivity,
                    mood: entry.myMood,
                    availability: entry.myAvailability,
                    sceneKey: entry.mySceneKey,
                    halo: entry.myAvatar == "girl" ? palette.haloGirl : palette.haloBoy
                )
            }

            if family != .systemSmall && entry.showSync && entry.pendingRequest.isEmpty {
                Text(relativeSyncText(entry.lastSyncAt, now: entry.date, stale: entry.isStale))
                    .font(.system(size: 10))
                    .foregroundColor(palette.textSecondary.opacity(entry.isStale ? 0.72 : 0.92))
                    .lineLimit(1)
            }
        }
    }

    @ViewBuilder
    private var pendingBanner: some View {
        Text(pendingRequestLabel(entry.pendingRequest, compact: family == .systemSmall))
            .font(.system(size: family == .systemSmall ? 10 : 11, weight: .bold))
            .foregroundColor(palette.onAccent)
            .lineLimit(1)
            .padding(.horizontal, 10)
            .padding(.vertical, 3)
            .background(Capsule().fill(palette.accent))
    }

    @ViewBuilder
    private var noteBubble: some View {
        let sender = entry.latestNoteSender
        let display = sender.isEmpty ? entry.latestNoteText : "\(sender): \(entry.latestNoteText)"
        Text(display)
            .font(.system(size: 10, weight: .medium))
            .foregroundColor(palette.textPrimary)
            .lineLimit(1)
            .padding(.horizontal, 10)
            .padding(.vertical, 3)
            .background(
                Capsule()
                    .fill(palette.pillBg.opacity(0.92))
                    .overlay(Capsule().stroke(palette.border.opacity(0.55), lineWidth: 0.75))
            )
    }

    @ViewBuilder
    private func characterSlot(
        name: String,
        avatar: String,
        activity: String,
        mood: String,
        availability: String,
        sceneKey: String,
        halo: Color
    ) -> some View {
        let imgSize: CGFloat = family == .systemSmall ? 48 : 56
        let isGirl = avatar == "girl"

        VStack(spacing: 3) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [halo.opacity(palette.isLight ? 0.24 : 0.34), .clear],
                            center: .center,
                            startRadius: 2,
                            endRadius: imgSize * 0.62
                        )
                    )
                    .frame(width: imgSize * 1.15, height: imgSize * 1.15)

                Image(resolveAssetName(preferredKey: sceneKey, avatar: avatar, activity: activity, mood: mood))
                    .resizable()
                    .scaledToFit()
                    .frame(width: imgSize, height: imgSize)
            }

            HStack(spacing: 3) {
                if entry.showAvailability && family == .systemSmall {
                    Circle()
                        .fill(palette.availabilityColor(availability))
                        .frame(width: 6, height: 6)
                }
                Text(name)
                    .font(.system(size: family == .systemSmall ? 10 : 11, weight: .bold))
                    .foregroundColor(palette.textPrimary)
                    .lineLimit(1)
            }

            if family != .systemSmall {
                if entry.showAvailability {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(palette.availabilityColor(availability))
                            .frame(width: 6, height: 6)
                        Text(availabilityLabel(availability, isGirl: isGirl))
                            .font(.system(size: 9.5, weight: .semibold))
                            .foregroundColor(palette.textPrimary)
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(palette.pillBg.opacity(0.85)))
                }

                if entry.showLabels {
                    Text("\(activityLabel(activity, isGirl: isGirl)) · \(moodLabel(mood, isGirl: isGirl))")
                        .font(.system(size: 9.5))
                        .foregroundColor(palette.textSecondary)
                        .lineLimit(1)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func starDots(color: Color) -> some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let points: [(CGFloat, CGFloat, CGFloat, Double)] = [
                (0.12, 0.16, 2.2, 0.55),
                (0.28, 0.10, 1.5, 0.38),
                (0.52, 0.14, 1.8, 0.45),
                (0.76, 0.12, 2.0, 0.50),
                (0.90, 0.24, 1.5, 0.35),
                (0.08, 0.72, 1.6, 0.36),
                (0.86, 0.78, 2.1, 0.48),
                (0.42, 0.88, 1.4, 0.32),
            ]
            ForEach(0..<points.count, id: \.self) { i in
                let p = points[i]
                Circle()
                    .fill(color.opacity(p.3))
                    .frame(width: p.2, height: p.2)
                    .position(x: w * p.0, y: h * p.1)
            }
        }
        .allowsHitTesting(false)
    }

    // MARK: Asset Resolution

    private func tier2FallbackMood(activity: String, mood: String) -> String {
        switch activity {
        case "sleeping": return "calm"
        case "break": return mood == "upset" ? "sad" : "happy"
        case "relaxing": return "happy"
        default: return "normal"
        }
    }

    private func resolveAssetName(preferredKey: String, avatar: String, activity: String, mood: String) -> String {
        var candidates: [String] = []
        if !preferredKey.isEmpty {
            candidates.append(preferredKey)
        }
        candidates.append("\(avatar)_\(activity)_\(mood)")
        candidates.append("\(avatar)_\(activity)_\(tier2FallbackMood(activity: activity, mood: mood))")
        candidates.append("\(avatar)_\(activity)_normal")
        if activity == "coding" {
            candidates.append("\(avatar)_working_normal")
        }
        if activity == "homework" || activity == "coding" {
            candidates.append("\(avatar)_studying_normal")
        }
        candidates.append("\(avatar)_base")

        for candidate in candidates where UIImage(named: candidate) != nil {
            return candidate
        }
        return "\(avatar)_base"
    }

    private func resolveTogetherAsset() -> String {
        let requester = entry.activeMomentRequester
        if entry.activeMomentStatus == "rejected" {
            return UIImage(named: "together_sad") != nil ? "together_sad" : "together_hug"
        }
        switch entry.activeMomentType {
        case "kiss":
            let base = entry.activeMomentVariant == "head" ? "together_kiss_head" : "together_kiss_cheek"
            let gendered = requester == "boy" ? "\(base)_girl" : base
            if UIImage(named: gendered) != nil { return gendered }
            if UIImage(named: base) != nil { return base }
            return "together_hug"
        case "im_here":
            return UIImage(named: "together_im_here") != nil ? "together_im_here" : "together_hug"
        default:
            return "together_hug"
        }
    }

    // MARK: Arabic Labels (Aligned with App & Android Widget V2)

    private func availabilityLabel(_ id: String, isGirl: Bool) -> String {
        switch id {
        case "do_not_disturb": return isGirl ? "مشغولة" : "مشغول"
        case "reply_later": return "هرد بعدين"
        case "can_call": return isGirl ? "تقدري ترني" : "تقدر ترن"
        default: return isGirl ? "فاضية" : "فاضي"
        }
    }

    private func activityLabel(_ id: String, isGirl: Bool) -> String {
        switch id {
        case "studying": return "بذاكر"
        case "at_work": return isGirl ? "في الجامعة" : "في الشغل"
        case "working": return isGirl ? "مشغولة في البيت" : "شغال على حاجة"
        case "coding": return "ببرمج"
        case "homework": return "بكتب واجب"
        case "break": return "باخد بريك"
        case "sleeping": return isGirl ? "نايمة" : "نايم"
        default: return isGirl ? "رايقة" : "رايق"
        }
    }

    private func moodLabel(_ id: String, isGirl: Bool) -> String {
        switch id {
        case "happy": return isGirl ? "مبسوطة" : "مبسوط"
        case "calm": return isGirl ? "هادية" : "هادي"
        case "sad": return isGirl ? "حزينة" : "حزين"
        case "upset": return isGirl ? "متضايقة" : "متضايق"
        case "missing_you": return isGirl ? "وحشتني" : "وحشتيني"
        default: return "عادي"
        }
    }

    private func relativeSyncText(_ sync: Date?, now: Date, stale: Bool) -> String {
        if stale { return "متحدّث من شوية" }
        guard let sync else { return "لسه دلوقتي" }
        let mins = Int(now.timeIntervalSince(sync) / 60)
        if mins < 1 { return "لسه دلوقتي" }
        if mins < 60 { return "من \(mins) د" }
        return "من \(mins / 60) س"
    }

    private func pendingRequestLabel(_ pending: String, compact: Bool) -> String {
        switch pending {
        case "kiss":
            return compact ? "طلب بوسة 🤍" : "طلب بوسة · اضغط للرد 🤍"
        case "hug":
            return compact ? "طلب حضن 🤍" : "طلب حضن · اضغط للرد 🤍"
        default:
            return ""
        }
    }

    private func activeMomentLabel() -> String {
        if entry.activeMomentStatus == "rejected" {
            return "مش دلوقتي"
        }
        switch entry.activeMomentType {
        case "kiss":
            return entry.activeMomentVariant == "head" ? "بوسة على الراس 🤍" : "بوسة على الخد 🤍"
        case "im_here":
            return "أنا هنا جنبك 🤍"
        default:
            return "حضن دافي 🤍"
        }
    }
}

// MARK: - iOS 15–18 Container Background Helper

private extension View {
    @ViewBuilder
    func applyWidgetBackground(palette: WidgetPalette) -> some View {
        let gradient = LinearGradient(
            colors: [palette.bgTop, palette.bgMid, palette.bgBottom],
            startPoint: .top,
            endPoint: .bottom
        )
        if #available(iOS 17.0, *) {
            self.containerBackground(for: .widget) { gradient }
        } else {
            self.background(gradient)
        }
    }
}

// MARK: - Widget Definition

struct BetweenUsWidget: Widget {
    let kind: String = "BetweenUsWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: BetweenUsProvider()) { entry in
            BetweenUsWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("بينّا")
        .description("شوفوا حالة بعض مباشرة من الشاشة الرئيسية")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// MARK: - Color Hex Helpers

private extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b, opacity: alpha)
    }

    init(hexString: String?, fallback: Color) {
        guard let raw = hexString?.trimmingCharacters(in: .whitespacesAndNewlines),
              !raw.isEmpty else {
            self = fallback
            return
        }
        let cleaned = raw.hasPrefix("#") ? String(raw.dropFirst()) : raw
        guard let value = UInt64(cleaned, radix: 16) else {
            self = fallback
            return
        }
        if cleaned.count == 6 {
            self.init(hex: UInt32(value))
        } else if cleaned.count == 8 {
            let a = Double((value >> 24) & 0xFF) / 255.0
            let rgb = UInt32(value & 0xFFFFFF)
            self.init(hex: rgb, alpha: a)
        } else {
            self = fallback
        }
    }
}
