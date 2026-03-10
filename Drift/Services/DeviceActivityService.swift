import Foundation
import DeviceActivity
import os

/// Reads behavioral data from the shared App Group container populated by
/// the DeviceActivityReport extension.
///
/// In DEBUG simulator builds, falls back to realistic simulated data so the
/// full app flow can be demonstrated. This fallback is compiled out entirely
/// in release builds — production only uses real Screen Time data.
@MainActor
final class DeviceActivityService: ObservableObject {

    @Published var currentSummary: BehavioralSummary?
    @Published var isSyncing = false
    @Published var syncError: SyncError?

    enum SyncError: Equatable {
        case noDataAvailable
        case staleData
    }

    private let logger = Logger(subsystem: "com.drift.app", category: "DeviceActivity")

    var todayFilter: DeviceActivityFilter {
        let calendar = Calendar.current
        let now = Date()
        let startOfDay = calendar.startOfDay(for: now)
        return DeviceActivityFilter(
            segment: .daily(during: DateInterval(start: startOfDay, end: now)),
            users: .all,
            devices: .init([.iPhone])
        )
    }

    func syncToday() async -> BehavioralSummary? {
        isSyncing = true
        syncError = nil
        defer { isSyncing = false }

        #if DEBUG && targetEnvironment(simulator)
        // On simulator, skip the shared container entirely and return simulated data
        try? await Task.sleep(for: .milliseconds(300))
        let simulated = SimulatedActivityData.generate()
        self.currentSummary = simulated
        logger.info("[DEBUG] Using simulated behavioral data: \(simulated.formattedScreenTime)")
        return simulated
        #else
        // Try reading real data from the extension's shared container
        try? await Task.sleep(for: .seconds(2))

        for attempt in 0..<5 {
            if let summary = readFromSharedContainer() {
                self.currentSummary = summary
                self.syncError = nil
                logger.info("Behavioral summary read: \(summary.formattedScreenTime) (attempt \(attempt + 1))")
                return summary
            }
            try? await Task.sleep(for: .milliseconds(800))
        }

        logger.warning("No behavioral data available from DeviceActivityReport extension")
        syncError = .noDataAvailable
        return nil
        #endif
    }

    // MARK: - Shared Container Read

    private func readFromSharedContainer() -> BehavioralSummary? {
        guard let defaults = UserDefaults(suiteName: SharedActivityStore.suiteName) else {
            logger.error("Failed to access App Group container")
            return nil
        }

        guard let data = defaults.data(forKey: SharedActivityStore.summaryKey) else {
            return nil
        }

        if let processed = try? JSONDecoder().decode(ExtensionSummary.self, from: data) {
            return convertToBehavioralSummary(processed)
        }

        if let summary = try? JSONDecoder().decode(BehavioralSummary.self, from: data) {
            return summary
        }

        logger.error("Failed to decode behavioral data from shared container")
        return nil
    }

    private func convertToBehavioralSummary(_ ext: ExtensionSummary) -> BehavioralSummary {
        let apps = ext.topApps.map { app in
            AppUsageRecord(
                bundleIdentifier: app.bundleId,
                displayName: app.name,
                category: mapCategory(app.category),
                minutes: app.minutes
            )
        }

        return BehavioralSummary(
            date: .now,
            totalScreenMinutes: ext.totalScreenMinutes,
            socialMediaMinutes: ext.socialMediaMinutes,
            entertainmentMinutes: ext.entertainmentMinutes,
            productiveMinutes: ext.productiveMinutes,
            messagingMinutes: ext.messagingMinutes,
            lateNightMinutes: ext.lateNightMinutes,
            pickupCount: ext.pickupCount,
            appSwitchCount: ext.appSwitchCount,
            focusSessions: ext.focusSessions,
            longestFocusBlock: ext.longestFocusBlock,
            calendarAdherence: 0,
            workHourDistractions: 0,
            firstPickupTime: ext.firstPickupTime,
            lastActivityTime: ext.lastActivityTime,
            bedtime: "",
            wakeTime: "",
            topApps: apps
        )
    }

    private func mapCategory(_ raw: String) -> AppCategory {
        switch raw {
        case "socialMedia":   return .socialMedia
        case "entertainment": return .entertainment
        case "productivity":  return .productivity
        case "messaging":     return .messaging
        case "browsing":      return .browsing
        default:              return .other
        }
    }
}

// MARK: - Extension Data Format

private struct ExtensionSummary: Codable {
    let totalScreenMinutes: Int
    let socialMediaMinutes: Int
    let entertainmentMinutes: Int
    let productiveMinutes: Int
    let messagingMinutes: Int
    let lateNightMinutes: Int
    let pickupCount: Int
    let appSwitchCount: Int
    let focusSessions: Int
    let longestFocusBlock: Int
    let firstPickupTime: String
    let lastActivityTime: String
    let topApps: [ExtensionAppRecord]
}

private struct ExtensionAppRecord: Codable {
    let bundleId: String
    let name: String
    let category: String
    let minutes: Int
    let pickups: Int
}

// MARK: - DEBUG-only Simulated Data
// Everything below is compiled out in release builds.

#if DEBUG
enum SimulatedActivityData {

    /// Generates a realistic day profile, cycling through three archetypes
    /// so each run shows a different scenario.
    static func generate() -> BehavioralSummary {
        let hour = Calendar.current.component(.hour, from: .now)
        let profileIndex = hour % 3 // rotates based on hour of day
        switch profileIndex {
        case 0:  return alignedDay()
        case 1:  return unsteadyDay()
        default: return driftingDay()
        }
    }

    // MARK: Aligned Day

    private static func alignedDay() -> BehavioralSummary {
        BehavioralSummary(
            date: .now,
            totalScreenMinutes: 185,
            socialMediaMinutes: 18,
            entertainmentMinutes: 22,
            productiveMinutes: 95,
            messagingMinutes: 28,
            lateNightMinutes: 0,
            pickupCount: 29,
            appSwitchCount: 42,
            focusSessions: 4,
            longestFocusBlock: 52,
            calendarAdherence: 88,
            workHourDistractions: 10,
            firstPickupTime: "7:15 AM",
            lastActivityTime: "10:20 PM",
            bedtime: "10:30 PM",
            wakeTime: "6:45 AM",
            topApps: [
                AppUsageRecord(bundleIdentifier: "md.obsidian", displayName: "Obsidian", category: .productivity, minutes: 48),
                AppUsageRecord(bundleIdentifier: "com.apple.safari", displayName: "Safari", category: .browsing, minutes: 31),
                AppUsageRecord(bundleIdentifier: "com.apple.MobileSMS", displayName: "Messages", category: .messaging, minutes: 28),
                AppUsageRecord(bundleIdentifier: "com.spotify.client", displayName: "Spotify", category: .entertainment, minutes: 22),
                AppUsageRecord(bundleIdentifier: "com.burbn.instagram", displayName: "Instagram", category: .socialMedia, minutes: 12),
                AppUsageRecord(bundleIdentifier: "com.apple.mobilecal", displayName: "Calendar", category: .productivity, minutes: 15),
            ]
        )
    }

    // MARK: Unsteady Day

    private static func unsteadyDay() -> BehavioralSummary {
        BehavioralSummary(
            date: .now,
            totalScreenMinutes: 312,
            socialMediaMinutes: 74,
            entertainmentMinutes: 58,
            productiveMinutes: 62,
            messagingMinutes: 48,
            lateNightMinutes: 32,
            pickupCount: 64,
            appSwitchCount: 115,
            focusSessions: 2,
            longestFocusBlock: 28,
            calendarAdherence: 52,
            workHourDistractions: 38,
            firstPickupTime: "6:40 AM",
            lastActivityTime: "12:15 AM",
            bedtime: "12:30 AM",
            wakeTime: "7:10 AM",
            topApps: [
                AppUsageRecord(bundleIdentifier: "com.burbn.instagram", displayName: "Instagram", category: .socialMedia, minutes: 42),
                AppUsageRecord(bundleIdentifier: "com.google.ios.youtube", displayName: "YouTube", category: .entertainment, minutes: 38),
                AppUsageRecord(bundleIdentifier: "com.notion.id", displayName: "Notion", category: .productivity, minutes: 45),
                AppUsageRecord(bundleIdentifier: "com.tinyspeck.chatlyio", displayName: "Slack", category: .messaging, minutes: 32),
                AppUsageRecord(bundleIdentifier: "com.zhiliaoapp.musically", displayName: "TikTok", category: .socialMedia, minutes: 22),
                AppUsageRecord(bundleIdentifier: "com.apple.safari", displayName: "Safari", category: .browsing, minutes: 42),
            ]
        )
    }

    // MARK: Drifting Day

    private static func driftingDay() -> BehavioralSummary {
        BehavioralSummary(
            date: .now,
            totalScreenMinutes: 462,
            socialMediaMinutes: 155,
            entertainmentMinutes: 118,
            productiveMinutes: 32,
            messagingMinutes: 82,
            lateNightMinutes: 85,
            pickupCount: 112,
            appSwitchCount: 195,
            focusSessions: 0,
            longestFocusBlock: 12,
            calendarAdherence: 18,
            workHourDistractions: 72,
            firstPickupTime: "5:50 AM",
            lastActivityTime: "2:30 AM",
            bedtime: "2:45 AM",
            wakeTime: "9:30 AM",
            topApps: [
                AppUsageRecord(bundleIdentifier: "com.zhiliaoapp.musically", displayName: "TikTok", category: .socialMedia, minutes: 82),
                AppUsageRecord(bundleIdentifier: "com.google.ios.youtube", displayName: "YouTube", category: .entertainment, minutes: 75),
                AppUsageRecord(bundleIdentifier: "com.burbn.instagram", displayName: "Instagram", category: .socialMedia, minutes: 55),
                AppUsageRecord(bundleIdentifier: "com.apple.safari", displayName: "Safari", category: .browsing, minutes: 60),
                AppUsageRecord(bundleIdentifier: "com.apple.MobileSMS", displayName: "Messages", category: .messaging, minutes: 42),
                AppUsageRecord(bundleIdentifier: "com.notion.id", displayName: "Notion", category: .productivity, minutes: 20),
            ]
        )
    }
}
#endif
