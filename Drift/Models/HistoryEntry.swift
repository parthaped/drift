import Foundation

struct HistoryEntry: Codable, Identifiable {
    let id: UUID
    let date: Date
    let score: Int
    let statusLabel: String
    let poem: String

    init(from snapshot: DailyBehaviorSnapshot) {
        self.id = snapshot.id
        self.date = snapshot.date
        self.score = snapshot.result.score
        self.statusLabel = snapshot.result.statusLabel
        self.poem = snapshot.insights.poem
    }

    var shortDay: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }

    var fullDay: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter.string(from: date)
    }

    var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }
}
