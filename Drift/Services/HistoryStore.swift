import Foundation
import os

/// Persists daily snapshots and history entries locally using UserDefaults.
/// A production version would use SwiftData or Core Data.
@MainActor
final class HistoryStore: ObservableObject {

    @Published var entries: [HistoryEntry] = []
    @Published var snapshots: [DailyBehaviorSnapshot] = []

    private let logger = Logger(subsystem: "com.drift.app", category: "History")
    private let snapshotsKey = "drift.snapshots"
    private let entriesKey = "drift.entries"

    init() {
        load()
    }

    func save(snapshot: DailyBehaviorSnapshot) {
        snapshots.insert(snapshot, at: 0)
        let entry = HistoryEntry(from: snapshot)
        entries.insert(entry, at: 0)

        if snapshots.count > 30 { snapshots = Array(snapshots.prefix(30)) }
        if entries.count > 30 { entries = Array(entries.prefix(30)) }

        persist()
        logger.info("Saved snapshot: score \(snapshot.result.score)")
    }

    func clear() {
        snapshots.removeAll()
        entries.removeAll()
        persist()
    }

    var recentEntries: [HistoryEntry] {
        Array(entries.prefix(7))
    }

    var weeklyAverageScore: Int? {
        let recent = Array(entries.prefix(7))
        guard !recent.isEmpty else { return nil }
        return recent.reduce(0) { $0 + $1.score } / recent.count
    }

    var weeklyTrend: String {
        let recent = Array(entries.prefix(7))
        guard recent.count >= 2 else { return "Not enough data yet." }

        let scores = recent.map(\.score)
        let avg = scores.reduce(0, +) / scores.count
        let trend = scores.first! - scores.last!

        if trend > 10 {
            return "Your trajectory is bending toward alignment. Average: \(avg)%. The momentum is real."
        }
        if trend < -10 {
            return "Recent days show increasing drift. Average: \(avg)%. Stay curious about what shifted."
        }
        return "Steady navigation this week. Average alignment: \(avg)%. Small, consistent signals compound."
    }

    // MARK: - Persistence

    private func persist() {
        let encoder = JSONEncoder()
        if let data = try? encoder.encode(snapshots) {
            UserDefaults.standard.set(data, forKey: snapshotsKey)
        }
        if let data = try? encoder.encode(entries) {
            UserDefaults.standard.set(data, forKey: entriesKey)
        }
    }

    private func load() {
        let decoder = JSONDecoder()
        if let data = UserDefaults.standard.data(forKey: snapshotsKey),
           let decoded = try? decoder.decode([DailyBehaviorSnapshot].self, from: data) {
            snapshots = decoded
        }
        if let data = UserDefaults.standard.data(forKey: entriesKey),
           let decoded = try? decoder.decode([HistoryEntry].self, from: data) {
            entries = decoded
        }
    }
}
