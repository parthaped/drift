import SwiftUI

@MainActor
final class OnboardingViewModel: ObservableObject {

    enum Screen: Equatable {
        case welcome
        case traitSelection
        case authorization
        case syncing
        case behavioralSummary
        case result
        case trajectory
        case history
        case historyDetail
    }

    @Published var currentScreen: Screen = .welcome
    @Published var selectedTraits: [FutureTrait] = []
    @Published var currentSummary: BehavioralSummary?
    @Published var supplementarySignals = SupplementarySignals()
    @Published var currentResult: AlignmentResult?
    @Published var currentInsights: GeneratedInsights?
    @Published var selectedSnapshot: DailyBehaviorSnapshot?

    let authService = ScreenTimeAuthorizationService()
    let deviceService = DeviceActivityService()
    let scoringService = AlignmentScoringService()
    let insightService = InsightGenerationService()
    let historyStore = HistoryStore()

    init() {
        authService.checkExistingAuthorization()
        #if DEBUG && targetEnvironment(simulator)
        historyStore.seedIfEmpty(scoringService: scoringService, insightService: insightService)
        #endif
    }

    func navigate(to screen: Screen) {
        withAnimation(.easeInOut(duration: 0.35)) {
            currentScreen = screen
        }
    }

    func startOver() {
        selectedTraits = []
        currentSummary = nil
        supplementarySignals = SupplementarySignals()
        currentResult = nil
        currentInsights = nil
        selectedSnapshot = nil
        navigate(to: .welcome)
    }

    func computeAlignment() {
        guard let summary = currentSummary, !selectedTraits.isEmpty else { return }

        let result = scoringService.score(
            traits: selectedTraits,
            summary: summary,
            supplementary: supplementarySignals
        )
        let insights = insightService.generate(
            result: result, summary: summary,
            traits: selectedTraits, supplementary: supplementarySignals
        )

        self.currentResult = result
        self.currentInsights = insights

        let snapshot = DailyBehaviorSnapshot(
            date: summary.date,
            traits: selectedTraits,
            summary: summary,
            result: result,
            insights: insights
        )
        historyStore.save(snapshot: snapshot)
    }

    func viewSnapshotDetail(_ snapshot: DailyBehaviorSnapshot) {
        selectedSnapshot = snapshot
        navigate(to: .historyDetail)
    }
}
