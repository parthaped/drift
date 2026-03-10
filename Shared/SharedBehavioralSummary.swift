import Foundation

/// Lightweight summary written by the DeviceActivityReport extension
/// and read by the main app. Kept in Shared/ so both targets can access it.
struct SharedBehavioralSummary: Codable {
    let date: Date
    var totalScreenSeconds: TimeInterval = 0
    var socialMediaSeconds: TimeInterval = 0
    var entertainmentSeconds: TimeInterval = 0
    var productivitySeconds: TimeInterval = 0
    var messagingSeconds: TimeInterval = 0
    var browsingSeconds: TimeInterval = 0
    var numberOfPickups: Int = 0
    var numberOfNotifications: Int = 0
    var appSegments: [SharedAppSegment] = []

    var totalScreenMinutes: Int { Int(totalScreenSeconds / 60) }
    var socialMediaMinutes: Int { Int(socialMediaSeconds / 60) }
    var entertainmentMinutes: Int { Int(entertainmentSeconds / 60) }
    var productivityMinutes: Int { Int(productivitySeconds / 60) }
    var messagingMinutes: Int { Int(messagingSeconds / 60) }
    var browsingMinutes: Int { Int(browsingSeconds / 60) }

    static func save(_ summary: SharedBehavioralSummary) {
        guard let defaults = DriftConstants.sharedDefaults else { return }
        if let data = try? JSONEncoder().encode(summary) {
            defaults.set(data, forKey: DriftConstants.summaryKey)
            defaults.set(Date(), forKey: DriftConstants.lastSyncKey)
        }
    }

    static func load() -> SharedBehavioralSummary? {
        guard let defaults = DriftConstants.sharedDefaults,
              let data = defaults.data(forKey: DriftConstants.summaryKey),
              let summary = try? JSONDecoder().decode(SharedBehavioralSummary.self, from: data)
        else { return nil }
        return summary
    }

    static func lastSyncDate() -> Date? {
        DriftConstants.sharedDefaults?.object(forKey: DriftConstants.lastSyncKey) as? Date
    }
}

struct SharedAppSegment: Codable, Identifiable {
    let id: String
    let displayName: String
    let categoryName: String
    var durationSeconds: TimeInterval = 0
    var numberOfPickups: Int = 0

    var durationMinutes: Int { Int(durationSeconds / 60) }
}
