@preconcurrency import DeviceActivity
import SwiftUI

struct DriftReportConfig: Sendable {
    let totalMinutes: Int
    let pickups: Int
    let appCount: Int
}

struct DriftDeviceActivityReport: DeviceActivityReportScene {

    let context: DeviceActivityReport.Context = .init(rawValue: "drift.daily")

    let content: (DriftReportConfig) -> ReportContentView = { config in
        ReportContentView(totalMinutes: config.totalMinutes, pickups: config.pickups)
    }

    func makeConfiguration(
        representing data: DeviceActivityResults<DeviceActivityData>
    ) async -> DriftReportConfig {
        var summary = SharedBehavioralSummary(date: .now)
        var appSegments: [SharedAppSegment] = []

        for await activityData in data {
            summary.totalScreenSeconds += activityData.totalActivityDuration

            for await segment in activityData.activitySegments {
                summary.numberOfPickups += segment.numberOfPickups

                for await categoryActivity in segment.categories {
                    let duration = categoryActivity.totalActivityDuration
                    let categoryName = categoryActivity.category.localizedDisplayName ?? "Other"
                    let lowered = categoryName.lowercased()

                    if lowered.contains("social") {
                        summary.socialMediaSeconds += duration
                    } else if lowered.contains("entertainment") || lowered.contains("game") {
                        summary.entertainmentSeconds += duration
                    } else if lowered.contains("productiv") || lowered.contains("developer") || lowered.contains("business") || lowered.contains("education") {
                        summary.productivitySeconds += duration
                    } else if lowered.contains("messag") || lowered.contains("communication") {
                        summary.messagingSeconds += duration
                    } else if lowered.contains("brows") || lowered.contains("information") || lowered.contains("reading") {
                        summary.browsingSeconds += duration
                    }

                    for await appActivity in categoryActivity.applications {
                        let appName = appActivity.application.localizedDisplayName ?? "Unknown"
                        let appID = appActivity.application.bundleIdentifier ?? UUID().uuidString

                        appSegments.append(SharedAppSegment(
                            id: appID,
                            displayName: appName,
                            categoryName: categoryName,
                            durationSeconds: appActivity.totalActivityDuration,
                            numberOfPickups: appActivity.numberOfPickups
                        ))
                    }
                }
            }
        }

        let merged = Dictionary(grouping: appSegments, by: \.id)
            .map { (_, segments) -> SharedAppSegment in
                SharedAppSegment(
                    id: segments[0].id,
                    displayName: segments[0].displayName,
                    categoryName: segments[0].categoryName,
                    durationSeconds: segments.reduce(0) { $0 + $1.durationSeconds },
                    numberOfPickups: segments.reduce(0) { $0 + $1.numberOfPickups }
                )
            }
            .sorted { $0.durationSeconds > $1.durationSeconds }

        summary.appSegments = Array(merged.prefix(10))
        SharedBehavioralSummary.save(summary)

        return DriftReportConfig(
            totalMinutes: summary.totalScreenMinutes,
            pickups: summary.numberOfPickups,
            appCount: summary.appSegments.count
        )
    }
}

struct ReportContentView: View {
    let totalMinutes: Int
    let pickups: Int

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.title)
                .foregroundStyle(.green)
            Text("Drift synced")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}
