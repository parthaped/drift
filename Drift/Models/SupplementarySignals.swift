import Foundation

/// User-entered signals that the phone can't observe directly.
/// These supplement the device activity data to give a fuller picture of the day.
struct SupplementarySignals: Codable {

    // MARK: - Body & Movement
    var workedOut: Bool = false
    var workoutMinutes: Int = 0
    var outdoorMinutes: Int = 0
    var stepsEstimate: StepRange = .none
    var stretchedOrYoga: Bool = false

    // MARK: - Mind & Focus
    var meditated: Bool = false
    var meditationMinutes: Int = 0
    var readPhysicalBook: Bool = false
    var readingMinutes: Int = 0
    var journaled: Bool = false
    var deepWorkBlocks: Int = 0
    var learnedSomethingNew: Bool = false

    // MARK: - Nutrition & Hydration
    var mealQuality: MealQuality = .none
    var waterIntake: HydrationLevel = .none
    var avoidedJunkFood: Bool = false
    var cookedAtHome: Bool = false
    var caffeineLate: Bool = false

    // MARK: - Rest & Recovery
    var sleepQuality: SleepQuality = .none
    var tookBreaks: Bool = false
    var napped: Bool = false

    // MARK: - Connection
    var socialTimeIRL: Bool = false
    var calledSomeone: Bool = false
    var actOfKindness: Bool = false

    // MARK: - Enums

    enum StepRange: String, Codable, CaseIterable {
        case none = "—"
        case under3k = "<3k"
        case mid = "3–7k"
        case active = "7–12k"
        case high = "12k+"

        var bonus: Double {
            switch self {
            case .none: return 0
            case .under3k: return 0.5
            case .mid: return 1.5
            case .active: return 3.0
            case .high: return 4.5
            }
        }
    }

    enum MealQuality: String, Codable, CaseIterable {
        case none = "—"
        case poor = "Mostly junk"
        case mixed = "Mixed"
        case decent = "Mostly clean"
        case great = "All clean"

        var bonus: Double {
            switch self {
            case .none: return 0
            case .poor: return 0
            case .mixed: return 1.0
            case .decent: return 2.5
            case .great: return 4.0
            }
        }
    }

    enum HydrationLevel: String, Codable, CaseIterable {
        case none = "—"
        case low = "< 4 cups"
        case moderate = "4–6 cups"
        case good = "6–8 cups"
        case excellent = "8+ cups"

        var bonus: Double {
            switch self {
            case .none: return 0
            case .low: return 0.5
            case .moderate: return 1.5
            case .good: return 3.0
            case .excellent: return 4.0
            }
        }
    }

    enum SleepQuality: String, Codable, CaseIterable {
        case none = "—"
        case terrible = "Terrible"
        case poor = "Poor"
        case okay = "Okay"
        case good = "Good"
        case great = "Great"

        var bonus: Double {
            switch self {
            case .none: return 0
            case .terrible: return -2.0
            case .poor: return -0.5
            case .okay: return 1.0
            case .good: return 3.0
            case .great: return 5.0
            }
        }
    }

    // MARK: - Computed

    var hasAnyInput: Bool {
        workedOut || meditated || readPhysicalBook || outdoorMinutes > 0 ||
        journaled || socialTimeIRL || deepWorkBlocks > 0 || stretchedOrYoga ||
        learnedSomethingNew || mealQuality != .none || waterIntake != .none ||
        sleepQuality != .none || avoidedJunkFood || cookedAtHome ||
        tookBreaks || napped || calledSomeone || actOfKindness ||
        stepsEstimate != .none || caffeineLate
    }

    /// Overall alignment bonus from 0–25 based on all supplementary signals
    var alignmentBonus: Double {
        var bonus: Double = 0

        // Body
        if workedOut { bonus += min(5.0, Double(workoutMinutes) / 12.0) }
        if outdoorMinutes > 0 { bonus += min(3.0, Double(outdoorMinutes) / 20.0) }
        bonus += stepsEstimate.bonus
        if stretchedOrYoga { bonus += 1.5 }

        // Mind
        if meditated { bonus += min(3.0, Double(meditationMinutes) / 5.0) }
        if readPhysicalBook { bonus += min(3.0, Double(readingMinutes) / 10.0) }
        if journaled { bonus += 2.0 }
        bonus += min(3.0, Double(deepWorkBlocks) * 1.5)
        if learnedSomethingNew { bonus += 1.5 }

        // Nutrition
        bonus += mealQuality.bonus
        bonus += waterIntake.bonus
        if avoidedJunkFood { bonus += 1.0 }
        if cookedAtHome { bonus += 1.5 }
        if caffeineLate { bonus -= 1.5 }

        // Rest
        bonus += sleepQuality.bonus
        if tookBreaks { bonus += 1.5 }
        if napped { bonus += 1.0 }

        // Connection
        if socialTimeIRL { bonus += 2.0 }
        if calledSomeone { bonus += 1.0 }
        if actOfKindness { bonus += 1.5 }

        return max(0, min(25.0, bonus))
    }

    /// Per-trait bonuses — some supplementary signals matter more for certain traits
    func traitBonus(for trait: FutureTrait) -> Double {
        var bonus: Double = 0

        switch trait {
        case .healthy:
            if workedOut { bonus += min(6, Double(workoutMinutes) / 8.0) }
            if outdoorMinutes > 0 { bonus += min(3, Double(outdoorMinutes) / 15.0) }
            bonus += stepsEstimate.bonus
            bonus += mealQuality.bonus
            bonus += waterIntake.bonus * 0.8
            if avoidedJunkFood { bonus += 2 }
            if cookedAtHome { bonus += 2 }
            bonus += sleepQuality.bonus * 0.6
            if stretchedOrYoga { bonus += 2 }
            if caffeineLate { bonus -= 2 }

        case .calm:
            if meditated { bonus += min(6, Double(meditationMinutes) / 4.0) }
            if outdoorMinutes > 0 { bonus += 2.5 }
            bonus += sleepQuality.bonus * 0.8
            if stretchedOrYoga { bonus += 2 }
            if tookBreaks { bonus += 2 }
            if napped { bonus += 1.5 }
            bonus += waterIntake.bonus * 0.4
            if caffeineLate { bonus -= 2 }

        case .present:
            if socialTimeIRL { bonus += 5 }
            if calledSomeone { bonus += 2 }
            if outdoorMinutes > 0 { bonus += 3 }
            if meditated { bonus += 2.5 }
            if actOfKindness { bonus += 2 }
            if tookBreaks { bonus += 1.5 }

        case .focused:
            bonus += min(5, Double(deepWorkBlocks) * 2.5)
            if readPhysicalBook { bonus += 2 }
            bonus += sleepQuality.bonus * 0.5
            if meditated { bonus += 1.5 }
            if caffeineLate { bonus -= 1.5 }
            if tookBreaks { bonus += 1 }

        case .disciplined:
            bonus += min(5, Double(deepWorkBlocks) * 2.0)
            if workedOut { bonus += 2.5 }
            bonus += mealQuality.bonus * 0.6
            if avoidedJunkFood { bonus += 1.5 }
            bonus += sleepQuality.bonus * 0.5
            if cookedAtHome { bonus += 1 }

        case .intentional:
            bonus += min(4, Double(deepWorkBlocks) * 2.0)
            if readPhysicalBook { bonus += 2 }
            if journaled { bonus += 3 }
            bonus += mealQuality.bonus * 0.5
            if learnedSomethingNew { bonus += 2 }

        case .creative:
            if readPhysicalBook { bonus += min(4, Double(readingMinutes) / 8.0) }
            if journaled { bonus += 3.5 }
            if learnedSomethingNew { bonus += 2.5 }
            if outdoorMinutes > 0 { bonus += 2 }
            if meditated { bonus += 1.5 }

        case .consistent:
            if workedOut { bonus += 2.5 }
            if meditated { bonus += 2 }
            bonus += min(3, Double(deepWorkBlocks) * 1.5)
            bonus += mealQuality.bonus * 0.5
            bonus += sleepQuality.bonus * 0.5
            bonus += waterIntake.bonus * 0.3

        case .courageous:
            if workedOut { bonus += 3.5 }
            bonus += min(3, Double(deepWorkBlocks) * 1.5)
            if learnedSomethingNew { bonus += 2.5 }
            if actOfKindness { bonus += 1.5 }
            bonus += stepsEstimate.bonus * 0.5

        case .kind:
            if socialTimeIRL { bonus += 5 }
            if calledSomeone { bonus += 3 }
            if actOfKindness { bonus += 4 }
            if journaled { bonus += 1.5 }
            if cookedAtHome { bonus += 1 }
        }

        return max(0, min(15.0, bonus))
    }
}
