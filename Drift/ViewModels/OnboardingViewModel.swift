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
    }

    @Published var currentScreen: Screen = .welcome
    @Published var selectedTraits: [FutureTrait] = []
    @Published var currentSummary: BehavioralSummary?
    @Published var currentResult: AlignmentResult?
    @Published var currentInsights: GeneratedInsights?

    let authService = ScreenTimeAuthorizationService()
    let deviceService = DeviceActivityService()
    let scoringService = AlignmentScoringService()
    let insightService = InsightGenerationService()
    let historyStore = HistoryStore()

    init() {
        authService.checkExistingAuthorization()
    }

    func navigate(to screen: Screen) {
        withAnimation(.easeInOut(duration: 0.35)) {
            currentScreen = screen
        }
    }

    func startOver() {
        selectedTraits = []
        currentSummary = nil
        currentResult = nil
        currentInsights = nil
        navigate(to: .welcome)
    }

    func computeAlignment() {
        guard let summary = currentSummary, !selectedTraits.isEmpty else { return }

        let result = scoringService.score(traits: selectedTraits, summary: summary)
        let insights = insightService.generate(result: result, summary: summary, traits: selectedTraits)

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
}
