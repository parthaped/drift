import Foundation
import os

@MainActor
final class HistoryStore: ObservableObject {

    @Published var entries: [HistoryEntry] = []
    @Published var snapshots: [DailyBehaviorSnapshot] = []

    private let logger = Logger(subsystem: "com.drift.app", category: "History")
    private let snapshotsKey = "drift.snapshots"
    private let entriesKey = "drift.entries"

    init() {
        load()
    }

    func save(snapshot: DailyBehaviorSnapshot) {
        snapshots.insert(snapshot, at: 0)
        let entry = HistoryEntry(from: snapshot)
        entries.insert(entry, at: 0)

        if snapshots.count > 30 { snapshots = Array(snapshots.prefix(30)) }
        if entries.count > 30 { entries = Array(entries.prefix(30)) }

        persist()
        logger.info("Saved snapshot: score \(snapshot.result.score)")
    }

    func snapshot(for entry: HistoryEntry) -> DailyBehaviorSnapshot? {
        snapshots.first { $0.id == entry.id }
    }

    func clear() {
        snapshots.removeAll()
        entries.removeAll()
        persist()
    }

    var recentEntries: [HistoryEntry] {
        Array(entries.prefix(7))
    }

    var weeklyAverageScore: Int? {
        let recent = Array(entries.prefix(7))
        guard !recent.isEmpty else { return nil }
        return recent.reduce(0) { $0 + $1.score } / recent.count
    }

    var weeklyTrend: String {
        let recent = Array(entries.prefix(7))
        guard recent.count >= 2 else { return "Not enough data yet." }

        let scores = recent.map(\.score)
        let avg = scores.reduce(0, +) / recent.count
        let trend = scores.first! - scores.last!

        if trend > 10 {
            return "Your trajectory is bending toward alignment. Average: \(avg)%. The momentum is real."
        }
        if trend < -10 {
            return "Recent days show increasing drift. Average: \(avg)%. Stay curious about what shifted."
        }
        return "Steady navigation this week. Average alignment: \(avg)%. Small, consistent signals compound."
    }

    // MARK: - Persistence

    private func persist() {
        let encoder = JSONEncoder()
        if let data = try? encoder.encode(snapshots) {
            UserDefaults.standard.set(data, forKey: snapshotsKey)
        }
        if let data = try? encoder.encode(entries) {
            UserDefaults.standard.set(data, forKey: entriesKey)
        }
    }

    private func load() {
        let decoder = JSONDecoder()
        if let data = UserDefaults.standard.data(forKey: snapshotsKey),
           let decoded = try? decoder.decode([DailyBehaviorSnapshot].self, from: data) {
            snapshots = decoded
        }
        if let data = UserDefaults.standard.data(forKey: entriesKey),
           let decoded = try? decoder.decode([HistoryEntry].self, from: data) {
            entries = decoded
        }
    }

    // MARK: - DEBUG Seed Data

    #if DEBUG
    func seedIfEmpty(scoringService: AlignmentScoringService, insightService: InsightGenerationService) {
        guard snapshots.isEmpty else { return }

        let traits: [FutureTrait] = [.focused, .calm, .disciplined, .healthy, .present]
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)

        let dayProfiles: [(daysAgo: Int, summary: BehavioralSummary)] = [
            (6, seedSummary(date: calendar.date(byAdding: .day, value: -6, to: today)!,
                            screen: 220, social: 45, ent: 35, prod: 72, msg: 30, late: 12,
                            pickups: 55, switches: 80, focus: 2, longest: 28, cal: 60, distract: 28,
                            first: "6:55 AM", last: "11:40 PM", bed: "11:50 PM", wake: "7:00 AM",
                            apps: [
                                ("com.burbn.instagram", "Instagram", .socialMedia, 32),
                                ("com.apple.safari", "Safari", .browsing, 38),
                                ("com.notion.id", "Notion", .productivity, 42),
                                ("com.google.ios.youtube", "YouTube", .entertainment, 28),
                                ("com.apple.MobileSMS", "Messages", .messaging, 24),
                            ])),

            (5, seedSummary(date: calendar.date(byAdding: .day, value: -5, to: today)!,
                            screen: 175, social: 15, ent: 20, prod: 98, msg: 22, late: 0,
                            pickups: 25, switches: 38, focus: 5, longest: 55, cal: 90, distract: 8,
                            first: "7:10 AM", last: "10:00 PM", bed: "10:15 PM", wake: "6:30 AM",
                            apps: [
                                ("md.obsidian", "Obsidian", .productivity, 52),
                                ("com.apple.safari", "Safari", .browsing, 28),
                                ("com.apple.MobileSMS", "Messages", .messaging, 22),
                                ("com.spotify.client", "Spotify", .entertainment, 20),
                                ("com.burbn.instagram", "Instagram", .socialMedia, 10),
                            ])),

            (4, seedSummary(date: calendar.date(byAdding: .day, value: -4, to: today)!,
                            screen: 380, social: 105, ent: 90, prod: 40, msg: 55, late: 65,
                            pickups: 95, switches: 150, focus: 0, longest: 15, cal: 22, distract: 58,
                            first: "6:10 AM", last: "1:45 AM", bed: "2:00 AM", wake: "8:45 AM",
                            apps: [
                                ("com.zhiliaoapp.musically", "TikTok", .socialMedia, 62),
                                ("com.google.ios.youtube", "YouTube", .entertainment, 55),
                                ("com.burbn.instagram", "Instagram", .socialMedia, 38),
                                ("com.apple.safari", "Safari", .browsing, 48),
                                ("com.apple.MobileSMS", "Messages", .messaging, 35),
                                ("com.notion.id", "Notion", .productivity, 25),
                            ])),

            (3, seedSummary(date: calendar.date(byAdding: .day, value: -3, to: today)!,
                            screen: 260, social: 55, ent: 42, prod: 78, msg: 35, late: 18,
                            pickups: 48, switches: 72, focus: 3, longest: 38, cal: 68, distract: 22,
                            first: "7:00 AM", last: "11:20 PM", bed: "11:35 PM", wake: "6:50 AM",
                            apps: [
                                ("com.notion.id", "Notion", .productivity, 48),
                                ("com.burbn.instagram", "Instagram", .socialMedia, 35),
                                ("com.google.ios.youtube", "YouTube", .entertainment, 32),
                                ("com.apple.safari", "Safari", .browsing, 34),
                                ("com.apple.MobileSMS", "Messages", .messaging, 28),
                                ("com.spotify.client", "Spotify", .entertainment, 10),
                            ])),

            (2, seedSummary(date: calendar.date(byAdding: .day, value: -2, to: today)!,
                            screen: 195, social: 22, ent: 25, prod: 88, msg: 30, late: 5,
                            pickups: 32, switches: 45, focus: 4, longest: 48, cal: 82, distract: 12,
                            first: "7:20 AM", last: "10:30 PM", bed: "10:40 PM", wake: "6:40 AM",
                            apps: [
                                ("md.obsidian", "Obsidian", .productivity, 45),
                                ("com.apple.safari", "Safari", .browsing, 30),
                                ("com.apple.MobileSMS", "Messages", .messaging, 25),
                                ("com.spotify.client", "Spotify", .entertainment, 22),
                                ("com.burbn.instagram", "Instagram", .socialMedia, 15),
                                ("com.apple.mobilecal", "Calendar", .productivity, 18),
                            ])),

            (1, seedSummary(date: calendar.date(byAdding: .day, value: -1, to: today)!,
                            screen: 310, social: 72, ent: 55, prod: 65, msg: 48, late: 28,
                            pickups: 62, switches: 105, focus: 2, longest: 30, cal: 55, distract: 35,
                            first: "6:45 AM", last: "12:10 AM", bed: "12:25 AM", wake: "7:15 AM",
                            apps: [
                                ("com.burbn.instagram", "Instagram", .socialMedia, 42),
                                ("com.google.ios.youtube", "YouTube", .entertainment, 38),
                                ("com.notion.id", "Notion", .productivity, 40),
                                ("com.tinyspeck.chatlyio", "Slack", .messaging, 32),
                                ("com.zhiliaoapp.musically", "TikTok", .socialMedia, 25),
                                ("com.apple.safari", "Safari", .browsing, 35),
                            ])),

            (0, seedSummary(date: today,
                            screen: 185, social: 18, ent: 22, prod: 95, msg: 28, late: 0,
                            pickups: 29, switches: 42, focus: 4, longest: 52, cal: 88, distract: 10,
                            first: "7:15 AM", last: "10:20 PM", bed: "10:30 PM", wake: "6:45 AM",
                            apps: [
                                ("md.obsidian", "Obsidian", .productivity, 48),
                                ("com.apple.safari", "Safari", .browsing, 31),
                                ("com.apple.MobileSMS", "Messages", .messaging, 28),
                                ("com.spotify.client", "Spotify", .entertainment, 22),
                                ("com.burbn.instagram", "Instagram", .socialMedia, 12),
                                ("com.apple.mobilecal", "Calendar", .productivity, 15),
                            ])),
        ]

        for profile in dayProfiles {
            let result = scoringService.score(traits: traits, summary: profile.summary)
            let insights = insightService.generate(result: result, summary: profile.summary, traits: traits)
            let snapshot = DailyBehaviorSnapshot(
                date: profile.summary.date,
                traits: traits,
                summary: profile.summary,
                result: result,
                insights: insights
            )
            snapshots.append(snapshot)
            entries.append(HistoryEntry(from: snapshot))
        }

        snapshots.sort { $0.date > $1.date }
        entries.sort { $0.date > $1.date }
        persist()
        logger.info("[DEBUG] Seeded \(self.snapshots.count) days of history")
    }

    private func seedSummary(
        date: Date, screen: Int, social: Int, ent: Int, prod: Int, msg: Int, late: Int,
        pickups: Int, switches: Int, focus: Int, longest: Int, cal: Int, distract: Int,
        first: String, last: String, bed: String, wake: String,
        apps: [(String, String, AppCategory, Int)]
    ) -> BehavioralSummary {
        BehavioralSummary(
            date: date,
            totalScreenMinutes: screen,
            socialMediaMinutes: social,
            entertainmentMinutes: ent,
            productiveMinutes: prod,
            messagingMinutes: msg,
            lateNightMinutes: late,
            pickupCount: pickups,
            appSwitchCount: switches,
            focusSessions: focus,
            longestFocusBlock: longest,
            calendarAdherence: cal,
            workHourDistractions: distract,
            firstPickupTime: first,
            lastActivityTime: last,
            bedtime: bed,
            wakeTime: wake,
            topApps: apps.map { AppUsageRecord(bundleIdentifier: $0.0, displayName: $0.1, category: $0.2, minutes: $0.3) }
        )
    }
    #endif
}
