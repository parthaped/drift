import Foundation

/// Trait-aware behavioral alignment scoring engine.
///
/// Computes a 0–100 alignment score by comparing observed behavioral signals
/// against the user's selected future-self traits. Each trait defines which
/// behavioral dimensions are rewarded and which are penalized.
struct AlignmentScoringService {

    // MARK: - Trait-specific weights

    private struct SignalRule {
        let dimension: BehavioralDimension
        let weight: Double
    }

    private static let rewardWeights: [FutureTrait: [SignalRule]] = [
        .focused:     [.init(dimension: .productiveMinutes, weight: 1.2), .init(dimension: .focusSessions, weight: 1.5), .init(dimension: .longestFocusBlock, weight: 1.3)],
        .calm:        [.init(dimension: .focusSessions, weight: 1.0), .init(dimension: .longestFocusBlock, weight: 1.0)],
        .disciplined: [.init(dimension: .productiveMinutes, weight: 1.3), .init(dimension: .focusSessions, weight: 1.2), .init(dimension: .calendarAdherence, weight: 1.4)],
        .healthy:     [.init(dimension: .longestFocusBlock, weight: 0.8)],
        .present:     [.init(dimension: .longestFocusBlock, weight: 1.2)],
        .consistent:  [.init(dimension: .focusSessions, weight: 1.3), .init(dimension: .calendarAdherence, weight: 1.5), .init(dimension: .productiveMinutes, weight: 1.0)],
        .intentional: [.init(dimension: .focusSessions, weight: 1.5), .init(dimension: .productiveMinutes, weight: 1.2), .init(dimension: .calendarAdherence, weight: 1.3)],
        .creative:    [.init(dimension: .longestFocusBlock, weight: 1.5), .init(dimension: .productiveMinutes, weight: 1.0)],
        .courageous:  [.init(dimension: .focusSessions, weight: 1.2), .init(dimension: .productiveMinutes, weight: 1.3)],
        .kind:        [.init(dimension: .messagingMinutes, weight: 0.6), .init(dimension: .longestFocusBlock, weight: 0.8)],
    ]

    private static let penaltyWeights: [FutureTrait: [SignalRule]] = [
        .focused:     [.init(dimension: .socialMediaMinutes, weight: 1.3), .init(dimension: .appSwitchCount, weight: 1.0), .init(dimension: .workHourDistractions, weight: 1.2)],
        .calm:        [.init(dimension: .pickupCount, weight: 1.4), .init(dimension: .appSwitchCount, weight: 1.3), .init(dimension: .lateNightMinutes, weight: 1.2)],
        .disciplined: [.init(dimension: .socialMediaMinutes, weight: 1.2), .init(dimension: .entertainmentMinutes, weight: 1.0), .init(dimension: .lateNightMinutes, weight: 1.0)],
        .healthy:     [.init(dimension: .lateNightMinutes, weight: 1.8), .init(dimension: .totalScreenMinutes, weight: 1.2), .init(dimension: .pickupCount, weight: 0.8)],
        .present:     [.init(dimension: .totalScreenMinutes, weight: 1.3), .init(dimension: .socialMediaMinutes, weight: 1.4), .init(dimension: .pickupCount, weight: 1.2), .init(dimension: .appSwitchCount, weight: 1.0)],
        .consistent:  [.init(dimension: .appSwitchCount, weight: 1.2), .init(dimension: .lateNightMinutes, weight: 1.0)],
        .intentional: [.init(dimension: .socialMediaMinutes, weight: 1.3), .init(dimension: .entertainmentMinutes, weight: 1.0), .init(dimension: .workHourDistractions, weight: 1.4)],
        .creative:    [.init(dimension: .appSwitchCount, weight: 1.3), .init(dimension: .socialMediaMinutes, weight: 0.8)],
        .courageous:  [.init(dimension: .entertainmentMinutes, weight: 1.2), .init(dimension: .socialMediaMinutes, weight: 1.0)],
        .kind:        [.init(dimension: .lateNightMinutes, weight: 1.0), .init(dimension: .totalScreenMinutes, weight: 0.8)],
    ]

    // MARK: - Scoring

    func score(traits: [FutureTrait], summary: BehavioralSummary) -> AlignmentResult {
        var totalReward: Double = 0
        var totalRewardWeight: Double = 0
        var totalPenalty: Double = 0
        var totalPenaltyWeight: Double = 0
        var dimensionScores: [String: (reward: Double, penalty: Double)] = [:]

        for trait in traits {
            let rewards = Self.rewardWeights[trait] ?? []
            for rule in rewards {
                let value = summary.value(for: rule.dimension)
                let s = min(1.0, value / rule.dimension.idealValue)
                totalReward += s * rule.weight
                totalRewardWeight += rule.weight
                let key = rule.dimension.rawValue
                var entry = dimensionScores[key] ?? (reward: 0, penalty: 0)
                entry.reward += s * rule.weight
                dimensionScores[key] = entry
            }

            let penalties = Self.penaltyWeights[trait] ?? []
            for rule in penalties {
                let value = summary.value(for: rule.dimension)
                let threshold = rule.dimension.idealValue
                let s: Double
                if value <= threshold {
                    s = 0
                } else {
                    s = min(1.0, (value - threshold) / (threshold * 1.5))
                }
                totalPenalty += s * rule.weight
                totalPenaltyWeight += rule.weight
                let key = rule.dimension.rawValue
                var entry = dimensionScores[key] ?? (reward: 0, penalty: 0)
                entry.penalty += s * rule.weight
                dimensionScores[key] = entry
            }
        }

        let rewardNorm = totalRewardWeight > 0 ? totalReward / totalRewardWeight : 0.5
        let penaltyNorm = totalPenaltyWeight > 0 ? totalPenalty / totalPenaltyWeight : 0
        let raw = (rewardNorm * 55) - (penaltyNorm * 30) + 30
        let total = max(0, min(100, Int(raw.rounded())))

        let breakdown = dimensionScores.mapValues { DimensionScore(reward: $0.reward, penalty: $0.penalty) }

        let traitScores = traits.map { trait -> TraitScore in
            TraitScore(trait: trait.rawValue, score: scoreSingleTrait(trait, summary: summary))
        }.sorted { $0.score > $1.score }

        return AlignmentResult(score: total, traitScores: traitScores, breakdown: breakdown)
    }

    private func scoreSingleTrait(_ trait: FutureTrait, summary: BehavioralSummary) -> Int {
        var rTotal: Double = 0, rWeight: Double = 0
        var pTotal: Double = 0, pWeight: Double = 0

        for rule in Self.rewardWeights[trait] ?? [] {
            let value = summary.value(for: rule.dimension)
            rTotal += min(1.0, value / rule.dimension.idealValue) * rule.weight
            rWeight += rule.weight
        }
        for rule in Self.penaltyWeights[trait] ?? [] {
            let value = summary.value(for: rule.dimension)
            let threshold = rule.dimension.idealValue
            if value > threshold {
                pTotal += min(1.0, (value - threshold) / (threshold * 1.5)) * rule.weight
            }
            pWeight += rule.weight
        }

        let rNorm = rWeight > 0 ? rTotal / rWeight : 0.5
        let pNorm = pWeight > 0 ? pTotal / pWeight : 0
        let raw = (rNorm * 55) - (pNorm * 30) + 30
        return max(0, min(100, Int(raw.rounded())))
    }
}
