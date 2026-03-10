import Foundation

struct AlignmentResult: Codable {
    let score: Int
    let traitScores: [TraitScore]
    let breakdown: [String: DimensionScore]

    var statusLabel: String {
        if score >= 70 { return "Aligned" }
        if score >= 40 { return "Unsteady" }
        return "Drifting"
    }

    var strongestTrait: TraitScore? { traitScores.first }
    var weakestTrait: TraitScore? { traitScores.last }
}

struct TraitScore: Codable, Identifiable {
    let trait: String
    let score: Int
    let topReward: String
    let topPenalty: String
    let explanation: String
    var id: String { trait }
}

struct DimensionScore: Codable {
    let reward: Double
    let penalty: Double
    var net: Double { reward - penalty }
}
