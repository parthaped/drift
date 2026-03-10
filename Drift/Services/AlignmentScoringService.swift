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

    func score(traits: [FutureTrait], summary: BehavioralSummary, supplementary: SupplementarySignals = SupplementarySignals()) -> AlignmentResult {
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
        let supplementaryBonus = supplementary.alignmentBonus
        let raw = (rewardNorm * 55) - (penaltyNorm * 30) + 30 + supplementaryBonus
        let total = max(0, min(100, Int(raw.rounded())))

        let breakdown = dimensionScores.mapValues { DimensionScore(reward: $0.reward, penalty: $0.penalty) }

        let traitScores = traits.map { trait -> TraitScore in
            scoreSingleTrait(trait, summary: summary, supplementary: supplementary)
        }.sorted { $0.score > $1.score }

        return AlignmentResult(score: total, traitScores: traitScores, breakdown: breakdown)
    }

    private func scoreSingleTrait(_ trait: FutureTrait, summary: BehavioralSummary, supplementary: SupplementarySignals = SupplementarySignals()) -> TraitScore {
        var rTotal: Double = 0, rWeight: Double = 0
        var pTotal: Double = 0, pWeight: Double = 0
        var bestReward: (dim: BehavioralDimension, score: Double) = (.productiveMinutes, 0)
        var worstPenalty: (dim: BehavioralDimension, score: Double) = (.socialMediaMinutes, 0)

        for rule in Self.rewardWeights[trait] ?? [] {
            let value = summary.value(for: rule.dimension)
            let s = min(1.0, value / rule.dimension.idealValue) * rule.weight
            rTotal += s
            rWeight += rule.weight
            if s > bestReward.score { bestReward = (rule.dimension, s) }
        }
        for rule in Self.penaltyWeights[trait] ?? [] {
            let value = summary.value(for: rule.dimension)
            let threshold = rule.dimension.idealValue
            let s: Double
            if value > threshold {
                s = min(1.0, (value - threshold) / (threshold * 1.5)) * rule.weight
            } else {
                s = 0
            }
            pTotal += s
            pWeight += rule.weight
            if s > worstPenalty.score { worstPenalty = (rule.dimension, s) }
        }

        let rNorm = rWeight > 0 ? rTotal / rWeight : 0.5
        let pNorm = pWeight > 0 ? pTotal / pWeight : 0
        let traitBonus = supplementary.traitBonus(for: trait)
        let raw = (rNorm * 55) - (pNorm * 30) + 30 + traitBonus
        let score = max(0, min(100, Int(raw.rounded())))

        let explanation = buildTraitExplanation(trait, score: score, summary: summary,
                                                 bestReward: bestReward.dim, worstPenalty: worstPenalty.dim,
                                                 supplementary: supplementary)

        return TraitScore(
            trait: trait.rawValue,
            score: score,
            topReward: bestReward.dim.label,
            topPenalty: worstPenalty.score > 0 ? worstPenalty.dim.label : "",
            explanation: explanation
        )
    }

    private func buildTraitExplanation(_ trait: FutureTrait, score: Int, summary: BehavioralSummary,
                                        bestReward: BehavioralDimension, worstPenalty: BehavioralDimension,
                                        supplementary: SupplementarySignals = SupplementarySignals()) -> String {
        let traitName = trait.rawValue
        let bonus = supplementary.traitBonus(for: trait)
        let bonusNote = bonus > 2 ? " Off-screen activity strengthened this." : ""

        if score >= 70 {
            return "Your \(bestReward.label) strongly supported becoming \(traitName) today.\(bonusNote)"
        } else if score >= 40 {
            return "\(bestReward.label.capitalized) moved you toward \(traitName), but \(worstPenalty.label) introduced drift.\(bonusNote)"
        } else {
            return "\(worstPenalty.label.capitalized) worked against your vision of becoming \(traitName).\(bonusNote)"
        }
    }
}
