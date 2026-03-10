import Foundation

/// Shared constants between the main app and extensions.
enum DriftConstants {
    static let appGroupID = "group.com.drift.app"
    static let summaryKey = "latestBehavioralSummary"
    static let lastSyncKey = "lastSyncDate"
    static let activityName = "com.drift.daily"

    static var sharedDefaults: UserDefaults? {
        UserDefaults(suiteName: appGroupID)
    }

    static var sharedContainerURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID)
    }
}
