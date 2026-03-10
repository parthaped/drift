import Foundation
import SwiftUI

@MainActor
final class BehavioralSummaryViewModel: ObservableObject {

    @Published var summary: BehavioralSummary?

    var topApps: [AppUsageRecord] {
        (summary?.topApps ?? [])
            .sorted { $0.minutes > $1.minutes }
            .prefix(6)
            .map { $0 }
    }

    var timeComposition: [(label: String, fraction: CGFloat, gradient: LinearGradient)] {
        guard let s = summary, s.totalScreenMinutes > 0 else { return [] }
        let total = CGFloat(s.totalScreenMinutes)
        var result: [(String, CGFloat, LinearGradient)] = []

        let prod = CGFloat(s.productiveMinutes) / total
        if prod > 0.01 { result.append(("Productive", prod, DriftTheme.Category.productivity)) }

        let social = CGFloat(s.socialMediaMinutes) / total
        if social > 0.01 { result.append(("Social", social, DriftTheme.Category.socialMedia)) }

        let ent = CGFloat(s.entertainmentMinutes) / total
        if ent > 0.01 { result.append(("Entertainment", ent, DriftTheme.Category.entertainment)) }

        let msg = CGFloat(s.messagingMinutes) / total
        if msg > 0.01 { result.append(("Messaging", msg, DriftTheme.Category.messaging)) }

        return result
    }

    var poem: String {
        guard let s = summary else { return "" }
        return InsightGenerationService().generate(
            result: AlignmentScoringService().score(traits: [], summary: s),
            summary: s,
            traits: []
        ).poem
    }

    var narrative: String {
        guard let s = summary else { return "" }
        return InsightGenerationService().generate(
            result: AlignmentScoringService().score(traits: [], summary: s),
            summary: s,
            traits: []
        ).narrative
    }
}
