import DeviceActivity
import ManagedSettings
import SwiftUI

struct DriftTotalActivityReport: DeviceActivityReportScene {
    typealias Configuration = ProcessedSummary
    typealias Content = ActivitySyncConfirmationView

    let context: DeviceActivityReport.Context = .init(rawValue: "DriftTotalActivity")

    func makeConfiguration(representing data: DeviceActivityResults<DeviceActivityData>) async -> ProcessedSummary {
        var totalDuration: TimeInterval = 0
        var socialDuration: TimeInterval = 0
        var entertainmentDuration: TimeInterval = 0
        var productivityDuration: TimeInterval = 0
        var messagingDuration: TimeInterval = 0
        var totalPickups = 0
        var appCount = 0
        var longestAppSession: TimeInterval = 0
        var lateNightDuration: TimeInterval = 0
        var firstActivityDate: Date?
        var lastActivityDate: Date?
        var appRecords: [ProcessedAppRecord] = []

        for await activityData in data {
            for await segment in activityData.activitySegments {
                totalDuration += segment.totalActivityDuration

                let segmentStart = segment.dateInterval.start
                let segmentEnd = segment.dateInterval.end

                if firstActivityDate == nil || segmentStart < (firstActivityDate ?? .distantFuture) {
                    firstActivityDate = segmentStart
                }
                if lastActivityDate == nil || segmentEnd > (lastActivityDate ?? .distantPast) {
                    lastActivityDate = segmentEnd
                }

                let calendar = Calendar.current
                let midnight = calendar.startOfDay(for: segmentStart)
                if let earlyEnd = calendar.date(byAdding: .hour, value: 5, to: midnight),
                   segmentStart >= midnight && segmentStart < earlyEnd {
                    lateNightDuration += segment.totalActivityDuration
                }
                if let prevLate = calendar.date(byAdding: .hour, value: 22,
                       to: calendar.date(byAdding: .day, value: -1, to: midnight)!),
                   segmentStart >= prevLate && segmentStart < midnight {
                    lateNightDuration += segment.totalActivityDuration
                }

                for await categoryActivity in segment.categories {
                    let catDuration = categoryActivity.totalActivityDuration
                    let categoryName = categoryActivity.category.localizedDisplayName ?? ""
                    let mapped = Self.mapCategory(categoryName)

                    switch mapped {
                    case .socialMedia:    socialDuration += catDuration
                    case .entertainment:  entertainmentDuration += catDuration
                    case .productivity:   productivityDuration += catDuration
                    case .messaging:      messagingDuration += catDuration
                    default: break
                    }

                    for await appActivity in categoryActivity.applications {
                        totalPickups += appActivity.numberOfPickups
                        appCount += 1
                        if appActivity.totalActivityDuration > longestAppSession {
                            longestAppSession = appActivity.totalActivityDuration
                        }

                        let name = appActivity.application.localizedDisplayName ?? "Unknown"
                        let bundleId = appActivity.application.bundleIdentifier ?? "unknown"
                        let mins = Int(appActivity.totalActivityDuration / 60)

                        if let idx = appRecords.firstIndex(where: { $0.bundleId == bundleId }) {
                            appRecords[idx].minutes += mins
                            appRecords[idx].pickups += appActivity.numberOfPickups
                        } else {
                            appRecords.append(ProcessedAppRecord(
                                bundleId: bundleId, name: name,
                                category: mapped.rawValue, minutes: mins,
                                pickups: appActivity.numberOfPickups
                            ))
                        }
                    }
                }
            }
        }

        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        let prodMins = Int(productivityDuration / 60)
        let focusEst: Int = {
            guard prodMins > 0, appCount > 0 else { return 0 }
            let avgLen = prodMins / max(1, appCount / 3)
            return avgLen >= 25 ? max(1, prodMins / 30) : max(0, prodMins / 45)
        }()

        let summary = ProcessedSummary(
            totalScreenMinutes: Int(totalDuration / 60),
            socialMediaMinutes: Int(socialDuration / 60),
            entertainmentMinutes: Int(entertainmentDuration / 60),
            productiveMinutes: prodMins,
            messagingMinutes: Int(messagingDuration / 60),
            lateNightMinutes: Int(lateNightDuration / 60),
            pickupCount: totalPickups,
            appSwitchCount: appCount,
            focusSessions: focusEst,
            longestFocusBlock: Int(longestAppSession / 60),
            firstPickupTime: firstActivityDate.map { formatter.string(from: $0) } ?? "",
            lastActivityTime: lastActivityDate.map { formatter.string(from: $0) } ?? "",
            topApps: Array(appRecords.sorted { $0.minutes > $1.minutes }.prefix(8))
        )

        if let defaults = UserDefaults(suiteName: "group.com.drift.app"),
           let encoded = try? JSONEncoder().encode(summary) {
            defaults.set(encoded, forKey: "drift.latestBehavioralSummary")
            defaults.set(Date(), forKey: "drift.lastSyncDate")
        }

        return summary
    }

    let content: (ProcessedSummary) -> ActivitySyncConfirmationView = { summary in
        ActivitySyncConfirmationView(summary: summary)
    }

    private enum MappedCategory: String {
        case socialMedia, entertainment, productivity, messaging, browsing, other
    }

    private static func mapCategory(_ name: String) -> MappedCategory {
        let lower = name.lowercased()
        if lower.contains("social") { return .socialMedia }
        if lower.contains("entertainment") || lower.contains("game") { return .entertainment }
        if lower.contains("productiv") || lower.contains("education") || lower.contains("developer") || lower.contains("business") { return .productivity }
        if lower.contains("message") || lower.contains("communication") { return .messaging }
        if lower.contains("browser") || lower.contains("reference") || lower.contains("news") { return .browsing }
        return .other
    }
}

struct ProcessedSummary: Codable, Sendable {
    var totalScreenMinutes: Int
    var socialMediaMinutes: Int
    var entertainmentMinutes: Int
    var productiveMinutes: Int
    var messagingMinutes: Int
    var lateNightMinutes: Int
    var pickupCount: Int
    var appSwitchCount: Int
    var focusSessions: Int
    var longestFocusBlock: Int
    var firstPickupTime: String
    var lastActivityTime: String
    var topApps: [ProcessedAppRecord]
}

struct ProcessedAppRecord: Codable, Sendable {
    var bundleId: String
    var name: String
    var category: String
    var minutes: Int
    var pickups: Int
}

struct ActivitySyncConfirmationView: View {
    let summary: ProcessedSummary
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(Color(red: 74/255, green: 158/255, blue: 255/255))
                .font(.system(size: 24))
            Text("Synced")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 10/255, green: 10/255, blue: 15/255))
    }
}
