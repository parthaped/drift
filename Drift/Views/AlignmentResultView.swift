import SwiftUI

struct AlignmentResultView: View {
    let result: AlignmentResult
    let insights: GeneratedInsights
    let traits: [FutureTrait]
    let onBack: () -> Void
    let onViewTrajectory: () -> Void

    @State private var appeared = false
    @State private var badgeVisible = false

    var body: some View {
        ZStack {
            DriftTheme.Background.primary
                .ignoresSafeArea()

            // Ambient state glow
            RadialGradient(
                colors: [DriftTheme.statusGlow(for: result.score), .clear],
                center: UnitPoint(x: 0.5, y: 0.35),
                startRadius: 0,
                endRadius: 300
            )
            .ignoresSafeArea()
            .opacity(0.5)

            VStack(spacing: 0) {
                DriftHeaderView(onBack: onBack)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 48) {
                        ProgressIndicatorView(currentStep: 3, totalSteps: 5)

                        Text("Today's Signal")
                            .font(DriftTheme.Typography.screenTitle)
                            .tracking(-0.3)
                            .foregroundStyle(DriftTheme.Text.primary)
                            .padding(.top, 32)

                        // Alignment meter + badge
                        VStack(spacing: 16) {
                            AlignmentRingView(score: result.score)
                                .opacity(appeared ? 1 : 0)
                                .scaleEffect(appeared ? 1 : 0.85)

                            StatusBadgeView(label: result.statusLabel, score: result.score)
                                .opacity(badgeVisible ? 1 : 0)
                                .offset(y: badgeVisible ? 0 : 10)
                        }

                        // Per-trait scores
                        if !result.traitScores.isEmpty {
                            traitScoresRow
                        }

                        // Insight cards
                        insightCards
                            .opacity(appeared ? 1 : 0)

                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal, 24)
                }

                GlowButton(title: "View Trajectory") { onViewTrajectory() }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 32)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(0.3)) {
                appeared = true
            }
            withAnimation(.easeOut(duration: 0.8).delay(1.5)) {
                badgeVisible = true
            }
        }
    }

    // MARK: - Trait Scores

    private var traitScoresRow: some View {
        HStack(spacing: 8) {
            ForEach(result.traitScores) { ts in
                VStack(spacing: 4) {
                    Text("\(ts.score)")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(DriftTheme.statusColor(for: ts.score))
                        .monospacedDigit()
                    Text(ts.trait)
                        .font(DriftTheme.Typography.micro)
                        .foregroundStyle(DriftTheme.Text.tertiary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .glassCard()
            }
        }
    }

    // MARK: - Insights

    private var insightCards: some View {
        VStack(spacing: 16) {
            InsightCardView(
                title: "Strongest Signal",
                content: insights.positiveDriver,
                variant: .positive,
                icon: "✨"
            )

            InsightCardView(
                title: "Drift Factor",
                content: insights.driftFactor,
                variant: .negative,
                icon: "🌊"
            )

            InsightCardView(
                title: "Reflection",
                content: insights.reflectiveInsight,
                variant: .neutral,
                icon: "🧭"
            )
        }
    }
}
