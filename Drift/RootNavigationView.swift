import SwiftUI

struct RootNavigationView: View {
    @StateObject private var onboarding = OnboardingViewModel()

    var body: some View {
        ZStack {
            DriftTheme.Background.primary
                .ignoresSafeArea()

            currentScreen
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .offset(x: 30)),
                    removal: .opacity.combined(with: .offset(x: -30))
                ))
                .id(onboarding.currentScreen)
        }
        .animation(.easeInOut(duration: 0.35), value: onboarding.currentScreen)
    }

    @ViewBuilder
    private var currentScreen: some View {
        switch onboarding.currentScreen {

        case .welcome:
            WelcomeView {
                onboarding.navigate(to: .traitSelection)
            }

        case .traitSelection:
            TraitSelectionView(
                onBack: { onboarding.navigate(to: .welcome) },
                onContinue: { selectedTraits in
                    onboarding.selectedTraits = selectedTraits
                    onboarding.navigate(to: .authorization)
                }
            )

        case .authorization:
            AuthorizationView(
                authService: onboarding.authService,
                onBack: { onboarding.navigate(to: .traitSelection) },
                onAuthorized: { onboarding.navigate(to: .syncing) }
            )

        case .syncing:
            SyncingSignalsView(
                deviceService: onboarding.deviceService
            ) { summary in
                onboarding.currentSummary = summary
                onboarding.navigate(to: .behavioralSummary)
            }

        case .behavioralSummary:
            if let summary = onboarding.currentSummary {
                BehavioralSummaryView(
                    summary: summary,
                    supplementary: $onboarding.supplementarySignals,
                    onBack: { onboarding.navigate(to: .syncing) },
                    onContinue: {
                        onboarding.computeAlignment()
                        onboarding.navigate(to: .result)
                    }
                )
            }

        case .result:
            if let result = onboarding.currentResult, let insights = onboarding.currentInsights {
                AlignmentResultView(
                    result: result,
                    insights: insights,
                    traits: onboarding.selectedTraits,
                    onBack: { onboarding.navigate(to: .behavioralSummary) },
                    onViewTrajectory: { onboarding.navigate(to: .trajectory) }
                )
            }

        case .trajectory:
            if let result = onboarding.currentResult, let insights = onboarding.currentInsights {
                TrajectoryView(
                    result: result,
                    insights: insights,
                    traits: onboarding.selectedTraits,
                    onBack: { onboarding.navigate(to: .result) },
                    onHistory: { onboarding.navigate(to: .history) },
                    onStartOver: { onboarding.startOver() }
                )
            }

        case .history:
            HistoryView(
                historyStore: onboarding.historyStore,
                onBack: { onboarding.navigate(to: .trajectory) },
                onStartOver: { onboarding.startOver() },
                onSelectSnapshot: { snapshot in
                    onboarding.viewSnapshotDetail(snapshot)
                }
            )

        case .historyDetail:
            if let snapshot = onboarding.selectedSnapshot {
                HistoryDetailView(
                    snapshot: snapshot,
                    onBack: { onboarding.navigate(to: .history) }
                )
            }
        }
    }
}
