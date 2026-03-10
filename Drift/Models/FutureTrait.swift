import Foundation

enum FutureTrait: String, CaseIterable, Codable, Identifiable {
    case focused = "Focused"
    case calm = "Calm"
    case disciplined = "Disciplined"
    case healthy = "Healthy"
    case present = "Present"
    case consistent = "Consistent"
    case intentional = "Intentional"
    case creative = "Creative"
    case courageous = "Courageous"
    case kind = "Kind"

    var id: String { rawValue }

    var description: String {
        switch self {
        case .focused: return "Sustained depth over scattered attention"
        case .calm: return "Steady rhythms over compulsive checking"
        case .disciplined: return "Structure and follow-through"
        case .healthy: return "Boundaries that protect rest and recovery"
        case .present: return "Less screen, more awareness"
        case .consistent: return "Stable patterns that compound"
        case .intentional: return "Choosing actions, not reacting to impulse"
        case .creative: return "Long blocks of undisturbed thought"
        case .courageous: return "Doing hard things instead of easy distractions"
        case .kind: return "Genuine connection over passive scrolling"
        }
    }

    /// Behavioral signals this trait rewards (higher = better alignment)
    var rewardSignals: [BehavioralDimension] {
        switch self {
        case .focused:     return [.productiveMinutes, .focusSessions, .longestFocusBlock]
        case .calm:        return [.focusSessions, .longestFocusBlock]
        case .disciplined: return [.productiveMinutes, .focusSessions, .calendarAdherence]
        case .healthy:     return [.longestFocusBlock]
        case .present:     return [.longestFocusBlock]
        case .consistent:  return [.focusSessions, .calendarAdherence, .productiveMinutes]
        case .intentional: return [.focusSessions, .productiveMinutes, .calendarAdherence]
        case .creative:    return [.longestFocusBlock, .productiveMinutes]
        case .courageous:  return [.focusSessions, .productiveMinutes]
        case .kind:        return [.longestFocusBlock]
        }
    }

    /// Behavioral signals this trait penalizes (higher = more drift)
    var penaltySignals: [BehavioralDimension] {
        switch self {
        case .focused:     return [.socialMediaMinutes, .appSwitchCount, .workHourDistractions]
        case .calm:        return [.pickupCount, .appSwitchCount, .lateNightMinutes]
        case .disciplined: return [.socialMediaMinutes, .entertainmentMinutes, .lateNightMinutes]
        case .healthy:     return [.lateNightMinutes, .totalScreenMinutes, .pickupCount]
        case .present:     return [.totalScreenMinutes, .socialMediaMinutes, .pickupCount, .appSwitchCount]
        case .consistent:  return [.appSwitchCount, .lateNightMinutes]
        case .intentional: return [.socialMediaMinutes, .entertainmentMinutes, .workHourDistractions]
        case .creative:    return [.appSwitchCount, .socialMediaMinutes]
        case .courageous:  return [.entertainmentMinutes, .socialMediaMinutes]
        case .kind:        return [.lateNightMinutes, .totalScreenMinutes]
        }
    }
}
