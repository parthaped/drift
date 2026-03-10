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

    var icon: String {
        switch self {
        case .focused:     return "scope"
        case .calm:        return "wind"
        case .disciplined: return "rectangle.split.3x3"
        case .healthy:     return "leaf"
        case .present:     return "eye"
        case .consistent:  return "repeat"
        case .intentional: return "target"
        case .creative:    return "paintbrush.pointed"
        case .courageous:  return "flame"
        case .kind:        return "heart"
        }
    }

    var description: String {
        switch self {
        case .focused:     return "Sustained depth over scattered attention"
        case .calm:        return "Steady rhythms over compulsive checking"
        case .disciplined: return "Structure and follow-through"
        case .healthy:     return "Boundaries that protect rest and recovery"
        case .present:     return "Less screen, more awareness"
        case .consistent:  return "Stable patterns that compound"
        case .intentional: return "Choosing actions, not reacting to impulse"
        case .creative:    return "Long blocks of undisturbed thought"
        case .courageous:  return "Doing hard things instead of easy distractions"
        case .kind:        return "Genuine connection over passive scrolling"
        }
    }

    /// What this trait rewards in plain language for the score breakdown
    var rewardExplanation: String {
        switch self {
        case .focused:     return "productive app time, focus sessions, sustained focus blocks"
        case .calm:        return "fewer pickups, smoother usage patterns, consistent rhythms"
        case .disciplined: return "productive output, schedule adherence, structured focus"
        case .healthy:     return "clean wind-down, limited late-night screen time"
        case .present:     return "lower total screen time, less passive scrolling"
        case .consistent:  return "regular focus sessions, routine patterns, steady output"
        case .intentional: return "planned focus blocks, less reactive social usage"
        case .creative:    return "long uninterrupted blocks, minimal context switching"
        case .courageous:  return "choosing productive depth over easy entertainment"
        case .kind:        return "meaningful connection, restful boundaries"
        }
    }

    /// What this trait penalizes in plain language
    var penaltyExplanation: String {
        switch self {
        case .focused:     return "social media, excessive app switching, work-hour distractions"
        case .calm:        return "compulsive pickups, rapid app switching, late-night activity"
        case .disciplined: return "social media excess, entertainment binges, late nights"
        case .healthy:     return "late-night screen time, high total usage, constant checking"
        case .present:     return "excessive screen time, social scrolling, interrupt patterns"
        case .consistent:  return "fragmented switching, erratic late-night patterns"
        case .intentional: return "reactive social media, passive entertainment, work distractions"
        case .creative:    return "context switching, attention fragmentation"
        case .courageous:  return "entertainment avoidance, passive social consumption"
        case .kind:        return "late-night isolation patterns, excessive total screen time"
        }
    }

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
