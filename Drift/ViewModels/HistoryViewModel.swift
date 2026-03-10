import Foundation

/// Prepares history data for the history timeline view.
@MainActor
final class HistoryViewModel: ObservableObject {

    @Published var entries: [HistoryEntry] = []
    @Published var weeklyAverage: Int?
    @Published var trendInsight: String = ""

    func load(from store: HistoryStore) {
        entries = store.recentEntries
        weeklyAverage = store.weeklyAverageScore
        trendInsight = store.weeklyTrend
    }
}
