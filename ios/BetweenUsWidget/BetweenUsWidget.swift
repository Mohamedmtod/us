import WidgetKit
import SwiftUI

private let appGroupId = "group.com.betweenus.betweenUs"

struct BetweenUsEntry: TimelineEntry {
    let date: Date
    let myName: String
    let myAvatar: String
    let myActivity: String
    let myMood: String
    let myAvailability: String
    let partnerName: String
    let partnerAvatar: String
    let partnerActivity: String
    let partnerMood: String
    let partnerAvailability: String
    let lastSyncAt: Date?
    let pendingRequest: String

    var isStale: Bool {
        guard let lastSyncAt else { return false }
        return date.timeIntervalSince(lastSyncAt) > 6 * 3600
    }
}

struct BetweenUsProvider: TimelineProvider {
    func placeholder(in context: Context) -> BetweenUsEntry {
        BetweenUsEntry(
            date: Date(),
            myName: "Mohamed",
            myAvatar: "boy",
            myActivity: "relaxing",
            myMood: "normal",
            myAvailability: "available",
            partnerName: "Tasbeeh",
            partnerAvatar: "girl",
            partnerActivity: "relaxing",
            partnerMood: "normal",
            partnerAvailability: "available",
            lastSyncAt: Date(),
            pendingRequest: ""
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
        let myEffective = effectiveActivity(raw: myRawActivity, expiresAt: myExpiresAt, at: date)

        let partnerRawActivity = nonEmpty(defaults?.string(forKey: "partner_activity"), fallback: "relaxing")
        let partnerExpiresAt = parseIsoDate(defaults?.string(forKey: "partner_activity_expires_at"))
        let partnerEffective = effectiveActivity(raw: partnerRawActivity, expiresAt: partnerExpiresAt, at: date)

        return BetweenUsEntry(
            date: date,
            myName: nonEmpty(defaults?.string(forKey: "my_name"), fallback: "Mohamed"),
            myAvatar: nonEmpty(defaults?.string(forKey: "my_avatar_type"), fallback: "boy"),
            myActivity: myEffective,
            myMood: nonEmpty(defaults?.string(forKey: "my_mood"), fallback: "normal"),
            myAvailability: nonEmpty(defaults?.string(forKey: "my_availability"), fallback: "available"),
            partnerName: nonEmpty(defaults?.string(forKey: "partner_name"), fallback: "Tasbeeh"),
            partnerAvatar: nonEmpty(defaults?.string(forKey: "partner_avatar_type"), fallback: "girl"),
            partnerActivity: partnerEffective,
            partnerMood: nonEmpty(defaults?.string(forKey: "partner_mood"), fallback: "normal"),
            partnerAvailability: nonEmpty(defaults?.string(forKey: "partner_availability"), fallback: "available"),
            lastSyncAt: parseIsoDate(defaults?.string(forKey: "last_sync_at")),
            pendingRequest: defaults?.string(forKey: "pending_request")?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        )
    }

    private func effectiveActivity(raw: String, expiresAt: Date?, at date: Date) -> String {
        if let expiresAt, date > expiresAt {
            return "relaxing"
        }
        return raw
    }

    private func nonEmpty(_ value: String?, fallback: String) -> String {
        guard let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines),
              !trimmed.isEmpty else {
            return fallback
        }
        return trimmed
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

struct BetweenUsWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    var entry: BetweenUsProvider.Entry

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: 0x082674), Color(hex: 0x0F4456)],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(spacing: 6) {
                HStack(spacing: 12) {
                    characterSlot(
                        name: entry.myName,
                        avatar: entry.myAvatar,
                        activity: entry.myActivity,
                        mood: entry.myMood,
                        availability: entry.myAvailability,
                        showLabels: family != .systemSmall
                    )

                    characterSlot(
                        name: entry.partnerName,
                        avatar: entry.partnerAvatar,
                        activity: entry.partnerActivity,
                        mood: entry.partnerMood,
                        availability: entry.partnerAvailability,
                        showLabels: family != .systemSmall
                    )
                }

                if family != .systemSmall {
                    Text(relativeSyncText(entry.lastSyncAt, now: entry.date, stale: entry.isStale))
                        .font(.caption2)
                        .foregroundColor(Color(hex: 0xD5D1EC).opacity(entry.isStale ? 0.72 : 0.95))
                }

                if !pendingRequestLabel(entry.pendingRequest).isEmpty {
                    Text(pendingRequestLabel(entry.pendingRequest))
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(Color(hex: 0xF5F3FF))
                        .lineLimit(1)
                }
            }
            .padding(10)
        }
        .widgetURL(URL(string: "betweenus://home"))
    }

    @ViewBuilder
    private func characterSlot(
        name: String,
        avatar: String,
        activity: String,
        mood: String,
        availability: String,
        showLabels: Bool
    ) -> some View {
        VStack(spacing: 4) {
            Image(resolveAssetName(avatar: avatar, activity: activity, mood: mood))
                .resizable()
                .scaledToFit()
                .frame(width: showLabels ? 58 : 52, height: showLabels ? 58 : 52)

            HStack(spacing: 4) {
                Circle()
                    .fill(availabilityColor(availability))
                    .frame(width: 7, height: 7)
                Text(name)
                    .font(.caption2.weight(.bold))
                    .foregroundColor(Color(hex: 0xF5F3FF))
                    .lineLimit(1)
            }

            if showLabels {
                Text("\(activityLabel(activity, avatar: avatar)) · \(moodLabel(mood, avatar: avatar))")
                    .font(.system(size: 10))
                    .foregroundColor(Color(hex: 0xD5D1EC))
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func tier2FallbackMood(activity: String, mood: String) -> String {
        switch activity {
        case "sleeping": return "calm"
        case "break": return mood == "upset" ? "sad" : "happy"
        case "relaxing": return "happy"
        default: return "normal"
        }
    }

    private func resolveAssetName(avatar: String, activity: String, mood: String) -> String {
        var candidates = [
            "\(avatar)_\(activity)_\(mood)",
            "\(avatar)_\(activity)_\(tier2FallbackMood(activity: activity, mood: mood))",
            "\(avatar)_\(activity)_normal",
        ]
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

    private func availabilityColor(_ id: String) -> Color {
        switch id {
        case "do_not_disturb": return Color(hex: 0xE07A8D)
        case "reply_later": return .yellow
        case "can_call": return Color(hex: 0x4DD0A1)
        default: return Color(hex: 0x2C7B91)
        }
    }

    private func activityLabel(_ id: String, avatar: String) -> String {
        let isGirl = avatar == "girl"
        switch id {
        case "studying": return "بذاكر"
        case "at_work": return isGirl ? "في الجامعة" : "في الشغل"
        case "working": return isGirl ? "مشغولة في البيت" : "شغال على حاجة"
        case "break": return "باخد بريك"
        case "sleeping": return isGirl ? "نايمة" : "نايم"
        default: return isGirl ? "رايقة" : "رايق"
        }
    }

    private func moodLabel(_ id: String, avatar: String) -> String {
        let isGirl = avatar == "girl"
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

    private func pendingRequestLabel(_ pending: String) -> String {
        switch pending {
        case "kiss": return "• طلب بوسة 🤍"
        case "hug": return "• طلب حضن 🤍"
        default: return ""
        }
    }
}

struct BetweenUsWidget: Widget {
    let kind: String = "BetweenUsWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: BetweenUsProvider()) { entry in
            BetweenUsWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Between Us")
        .description("See each other right on your Home Screen.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

private extension Color {
    init(hex: UInt32) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
