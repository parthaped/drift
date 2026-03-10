import Foundation
import DeviceActivity
import os

/// Reads behavioral data from the shared App Group container populated by
/// the DeviceActivityReport extension. No mock data — this service only reads
/// real data written by the extension after processing Screen Time signals.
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

    /// The DeviceActivityReport filter for today's data.
    var todayFilter: DeviceActivityFilter {
        let calendar = Calendar.current
        let now = Date()
        let startOfDay = calendar.startOfDay(for: now)

        return DeviceActivityFilter(
            segment: .daily(
                during: DateInterval(start: startOfDay, end: now)
            ),
            users: .all,
            devices: .init([.iPhone])
        )
    }

    /// Reads the latest behavioral summary from the shared App Group container.
    /// The data is written there by the DeviceActivityReport extension.
    func syncToday() async -> BehavioralSummary? {
        isSyncing = true
        syncError = nil
        defer { isSyncing = false }

        // Give the DeviceActivityReport extension time to process and write data
        try? await Task.sleep(for: .seconds(2))

        // Poll for data with retries (extension may need time to write)
        for attempt in 0..<5 {
            if let summary = readFromSharedContainer() {
                self.currentSummary = summary
                self.syncError = nil
                logger.info("Behavioral summary read: \(summary.formattedScreenTime) screen time (attempt \(attempt + 1))")
                return summary
            }
            try? await Task.sleep(for: .milliseconds(800))
        }

        // No data available from the extension
        logger.warning("No behavioral data available from DeviceActivityReport extension")
        syncError = .noDataAvailable
        return nil
    }

    /// Reads and decodes the summary from the App Group shared container.
    private func readFromSharedContainer() -> BehavioralSummary? {
        guard let defaults = UserDefaults(suiteName: SharedActivityStore.suiteName) else {
            logger.error("Failed to access App Group container")
            return nil
        }

        guard let data = defaults.data(forKey: SharedActivityStore.summaryKey) else {
            return nil
        }

        // Try decoding as the extension's ProcessedSummary format
        if let processed = try? JSONDecoder().decode(ExtensionSummary.self, from: data) {
            return convertToBehavioralSummary(processed)
        }

        // Try decoding directly as BehavioralSummary
        if let summary = try? JSONDecoder().decode(BehavioralSummary.self, from: data) {
            return summary
        }

        logger.error("Failed to decode behavioral data from shared container")
        return nil
    }

    /// Converts the extension's data format into our app's BehavioralSummary.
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

/// Mirrors the extension's output format for decoding.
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
