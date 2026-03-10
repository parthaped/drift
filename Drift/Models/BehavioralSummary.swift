import Foundation

/// Observable behavioral dimensions derived from device usage.
enum BehavioralDimension: String, CaseIterable, Codable {
    case totalScreenMinutes
    case socialMediaMinutes
    case entertainmentMinutes
    case productiveMinutes
    case messagingMinutes
    case lateNightMinutes
    case pickupCount
    case appSwitchCount
    case focusSessions
    case longestFocusBlock
    case calendarAdherence
    case workHourDistractions

    var label: String {
        switch self {
        case .totalScreenMinutes:    return "total screen time"
        case .socialMediaMinutes:    return "social media"
        case .entertainmentMinutes:  return "passive entertainment"
        case .productiveMinutes:     return "productive focus"
        case .messagingMinutes:      return "messaging"
        case .lateNightMinutes:      return "late-night screen use"
        case .pickupCount:           return "phone pickups"
        case .appSwitchCount:        return "app switching"
        case .focusSessions:         return "focus sessions"
        case .longestFocusBlock:     return "sustained focus"
        case .calendarAdherence:     return "schedule adherence"
        case .workHourDistractions:  return "work-hour distractions"
        }
    }

    /// Scoring ideal (reward ceiling) or threshold (penalty floor)
    var idealValue: Double {
        switch self {
        case .totalScreenMinutes:    return 180
        case .socialMediaMinutes:    return 30
        case .entertainmentMinutes:  return 40
        case .productiveMinutes:     return 90
        case .messagingMinutes:      return 40
        case .lateNightMinutes:      return 10
        case .pickupCount:           return 40
        case .appSwitchCount:        return 60
        case .focusSessions:         return 4
        case .longestFocusBlock:     return 45
        case .calendarAdherence:     return 85
        case .workHourDistractions:  return 15
        }
    }
}

/// A single app's usage record for one day.
struct AppUsageRecord: Codable, Identifiable {
    var id: String { bundleIdentifier }
    let bundleIdentifier: String
    let displayName: String
    let category: AppCategory
    let minutes: Int
}

enum AppCategory: String, Codable {
    case socialMedia
    case entertainment
    case productivity
    case messaging
    case browsing
    case other
}

/// Aggregated behavioral signals for a single day.
struct BehavioralSummary: Codable {
    let date: Date
    var totalScreenMinutes: Int = 0
    var socialMediaMinutes: Int = 0
    var entertainmentMinutes: Int = 0
    var productiveMinutes: Int = 0
    var messagingMinutes: Int = 0
    var lateNightMinutes: Int = 0
    var pickupCount: Int = 0
    var appSwitchCount: Int = 0
    var focusSessions: Int = 0
    var longestFocusBlock: Int = 0
    var calendarAdherence: Int = 0
    var workHourDistractions: Int = 0
    var firstPickupTime: String = ""
    var lastActivityTime: String = ""
    var bedtime: String = ""
    var wakeTime: String = ""
    var topApps: [AppUsageRecord] = []

    func value(for dimension: BehavioralDimension) -> Double {
        switch dimension {
        case .totalScreenMinutes:   return Double(totalScreenMinutes)
        case .socialMediaMinutes:   return Double(socialMediaMinutes)
        case .entertainmentMinutes: return Double(entertainmentMinutes)
        case .productiveMinutes:    return Double(productiveMinutes)
        case .messagingMinutes:     return Double(messagingMinutes)
        case .lateNightMinutes:     return Double(lateNightMinutes)
        case .pickupCount:          return Double(pickupCount)
        case .appSwitchCount:       return Double(appSwitchCount)
        case .focusSessions:        return Double(focusSessions)
        case .longestFocusBlock:    return Double(longestFocusBlock)
        case .calendarAdherence:    return Double(calendarAdherence)
        case .workHourDistractions: return Double(workHourDistractions)
        }
    }

    var intentionalRatio: Double {
        guard totalScreenMinutes > 0 else { return 0 }
        return Double(productiveMinutes) / Double(totalScreenMinutes)
    }

    var formattedScreenTime: String {
        formatMinutes(totalScreenMinutes)
    }

    func topApps(in category: AppCategory, limit: Int = 2) -> [AppUsageRecord] {
        topApps
            .filter { $0.category == category && $0.minutes > 0 }
            .sorted { $0.minutes > $1.minutes }
            .prefix(limit)
            .map { $0 }
    }
}

func formatMinutes(_ minutes: Int) -> String {
    if minutes < 60 { return "\(minutes)m" }
    let h = minutes / 60
    let m = minutes % 60
    return m > 0 ? "\(h)h \(m)m" : "\(h)h"
}
