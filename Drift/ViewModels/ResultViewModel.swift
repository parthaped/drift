import Foundation

/// Prepares alignment result data for the result and trajectory screens.
@MainActor
final class ResultViewModel: ObservableObject {

    @Published var result: AlignmentResult?
    @Published var insights: GeneratedInsights?
    @Published var summary: BehavioralSummary?
    @Published var traits: [FutureTrait] = []

    var score: Int { result?.score ?? 0 }
    var statusLabel: String { result?.statusLabel ?? "—" }
    var traitScores: [TraitScore] { result?.traitScores ?? [] }
}
