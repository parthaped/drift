import Foundation

/// Complete snapshot of a single day: behavioral data + computed alignment.
struct DailyBehaviorSnapshot: Codable, Identifiable {
    let id: UUID
    let date: Date
    let traits: [String]
    let summary: BehavioralSummary
    let result: AlignmentResult
    let insights: GeneratedInsights

    init(date: Date, traits: [FutureTrait], summary: BehavioralSummary, result: AlignmentResult, insights: GeneratedInsights) {
        self.id = UUID()
        self.date = date
        self.traits = traits.map(\.rawValue)
        self.summary = summary
        self.result = result
        self.insights = insights
    }

    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter.string(from: date)
    }

    var shortDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }
}

struct GeneratedInsights: Codable {
    let positiveDriver: String
    let driftFactor: String
    let reflectiveInsight: String
    let nextStep: String
    let strongestSignal: String
    let weakestSignal: String
    let currentState: String
    let futureState: String
    let narrative: String
    let poem: String
}
