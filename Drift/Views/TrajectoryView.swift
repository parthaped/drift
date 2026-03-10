import SwiftUI

struct TrajectoryView: View {
    let result: AlignmentResult
    let insights: GeneratedInsights
    let traits: [FutureTrait]
    let onBack: () -> Void
    let onHistory: () -> Void
    let onStartOver: () -> Void

    @State private var appeared = false

    var body: some View {
        ZStack {
            DriftTheme.Background.primary
                .ignoresSafeArea()

            VStack(spacing: 0) {
                DriftHeaderView(onBack: onBack)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 48) {
                        ProgressIndicatorView(currentStep: 4, totalSteps: 5)

                        VStack(spacing: 12) {
                            Text("Your Trajectory")
                                .font(DriftTheme.Typography.screenTitle)
                                .tracking(-0.3)
                                .foregroundStyle(DriftTheme.Text.primary)

                            Text("THE ARC FROM HERE TO BECOMING")
                                .font(.system(size: 11, weight: .medium))
                                .tracking(2)
                                .foregroundStyle(DriftTheme.Text.tertiary)
                        }
                        .padding(.top, 32)
                        .opacity(appeared ? 1 : 0)

                        // Trajectory card
                        TrajectoryCardView(
                            currentLabel: insights.currentState.capitalized,
                            futureLabel: insights.futureState.capitalized
                        )
                        .opacity(appeared ? 1 : 0)

                        // Insight cards
                        VStack(spacing: 16) {
                            InsightCardView(
                                title: "Alignment Anchor",
                                content: insights.positiveDriver,
                                variant: .positive,
                                icon: "anchor"
                            )

                            InsightCardView(
                                title: "Drift Pattern",
                                content: insights.driftFactor,
                                variant: .negative,
                                icon: "water.waves"
                            )

                            InsightCardView(
                                title: "Next Signal",
                                content: insights.nextStep,
                                variant: .positive,
                                icon: "arrow.right.circle"
                            )
                        }
                        .opacity(appeared ? 1 : 0)

                        // Poetic closing
                        VStack(spacing: 0) {
                            Text("You are not building a perfect record.")
                                .font(.system(size: 13, weight: .regular))
                                .italic()
                                .foregroundStyle(DriftTheme.Text.tertiary)
                            Text("You are steering toward a felt sense of becoming.")
                                .font(.system(size: 13, weight: .regular))
                                .italic()
                                .foregroundStyle(DriftTheme.Text.tertiary)
                        }
                        .multilineTextAlignment(.center)
                        .lineSpacing(6)
                        .padding(.vertical, 16)
                        .opacity(appeared ? 1 : 0)

                        Spacer(minLength: 120)
                    }
                    .padding(.horizontal, 24)
                }

                // Bottom actions
                VStack(spacing: 12) {
                    GlowButton(title: "Begin Tomorrow") { onStartOver() }
                    GlowButton(title: "View History", style: .ghost) { onHistory() }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(0.2)) {
                appeared = true
            }
        }
    }
}
