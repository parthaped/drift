import Foundation

/// Shared container keys and data structures for App Group communication
/// between the main app and the DeviceActivityReport extension.
enum SharedActivityStore {
    static let suiteName = "group.com.drift.app"
    static let summaryKey = "drift.latestBehavioralSummary"
    static let lastSyncKey = "drift.lastSyncDate"

    static var sharedDefaults: UserDefaults? {
        UserDefaults(suiteName: suiteName)
    }

    static func writeSummary(_ summary: BehavioralSummary) {
        guard let defaults = sharedDefaults else { return }
        if let data = try? JSONEncoder().encode(summary) {
            defaults.set(data, forKey: summaryKey)
            defaults.set(Date(), forKey: lastSyncKey)
        }
    }

    static func readSummary() -> BehavioralSummary? {
        guard let defaults = sharedDefaults,
              let data = defaults.data(forKey: summaryKey),
              let summary = try? JSONDecoder().decode(BehavioralSummary.self, from: data)
        else { return nil }
        return summary
    }

    static func lastSyncDate() -> Date? {
        sharedDefaults?.object(forKey: lastSyncKey) as? Date
    }

    static var isFresh: Bool {
        guard let last = lastSyncDate() else { return false }
        return Calendar.current.isDateInToday(last)
    }
}
