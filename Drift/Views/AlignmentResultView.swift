import SwiftUI

struct AlignmentResultView: View {
    let result: AlignmentResult
    let insights: GeneratedInsights
    let traits: [FutureTrait]
    let onBack: () -> Void
    let onViewTrajectory: () -> Void

    @State private var appeared = false
    @State private var badgeVisible = false
    @State private var cardsVisible = false

    var body: some View {
        ZStack {
            DriftTheme.Background.primary
                .ignoresSafeArea()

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
                    VStack(spacing: 40) {
                        ProgressIndicatorView(currentStep: 3, totalSteps: 5)

                        Text("Today's Signal")
                            .font(DriftTheme.Typography.screenTitle)
                            .tracking(-0.3)
                            .foregroundStyle(DriftTheme.Text.primary)
                            .padding(.top, 24)

                        // Alignment ring + badge
                        VStack(spacing: 16) {
                            AlignmentRingView(score: result.score)
                                .opacity(appeared ? 1 : 0)
                                .scaleEffect(appeared ? 1 : 0.85)

                            StatusBadgeView(label: result.statusLabel, score: result.score)
                                .opacity(badgeVisible ? 1 : 0)
                                .offset(y: badgeVisible ? 0 : 10)
                        }

                        // Score explanation
                        scoreExplanationCard
                            .opacity(badgeVisible ? 1 : 0)

                        // Per-trait breakdown
                        if !result.traitScores.isEmpty {
                            traitBreakdownSection
                                .opacity(cardsVisible ? 1 : 0)
                        }

                        // Insight cards
                        insightCards
                            .opacity(cardsVisible ? 1 : 0)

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
            withAnimation(.easeOut(duration: 0.8).delay(0.3)) { appeared = true }
            withAnimation(.easeOut(duration: 0.8).delay(1.5)) { badgeVisible = true }
            withAnimation(.easeOut(duration: 0.8).delay(2.0)) { cardsVisible = true }
        }
    }

    // MARK: - Score Explanation

    private var scoreExplanationCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("HOW YOUR SCORE IS CALCULATED")
                .font(.system(size: 11, weight: .medium))
                .tracking(2)
                .foregroundStyle(DriftTheme.Text.tertiary)

            Text("Drift compares your observed digital behavior against the traits you selected. Each trait defines what signals are rewarded and what introduces drift.")
                .font(.system(size: 13, weight: .regular))
                .foregroundStyle(DriftTheme.Text.secondary)
                .lineSpacing(4)

            HStack(spacing: 16) {
                scoreMethodPill(
                    icon: "arrow.up.right",
                    label: "Rewards",
                    detail: "focus, productivity, calm patterns",
                    color: DriftTheme.Aligned.solid
                )
                scoreMethodPill(
                    icon: "arrow.down.right",
                    label: "Penalties",
                    detail: "fragmentation, late-night, excess",
                    color: DriftTheme.Drifting.solid
                )
            }
        }
        .padding(DriftTheme.Spacing.md)
        .glassCard()
    }

    private func scoreMethodPill(icon: String, label: String, detail: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(color)
                Text(label)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(DriftTheme.Text.primary)
            }
            Text(detail)
                .font(.system(size: 10, weight: .regular))
                .foregroundStyle(DriftTheme.Text.tertiary)
                .lineSpacing(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Trait Breakdown

    private var traitBreakdownSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("TRAIT-BY-TRAIT BREAKDOWN")
                .font(.system(size: 11, weight: .medium))
                .tracking(2)
                .foregroundStyle(DriftTheme.Text.tertiary)

            ForEach(result.traitScores) { ts in
                traitScoreCard(ts)
            }
        }
    }

    private func traitScoreCard(_ ts: TraitScore) -> some View {
        let traitEnum = FutureTrait(rawValue: ts.trait)

        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                if let t = traitEnum {
                    Image(systemName: t.icon)
                        .font(.system(size: 14, weight: .light))
                        .foregroundStyle(DriftTheme.statusColor(for: ts.score))
                        .frame(width: 20)
                }

                Text(ts.trait)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(DriftTheme.Text.primary)

                Spacer()

                Text("\(ts.score)")
                    .font(.system(size: 18, weight: .light, design: .rounded))
                    .foregroundStyle(DriftTheme.statusColor(for: ts.score))
                    .monospacedDigit()
            }

            // Score bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(DriftTheme.Background.surface)
                        .frame(height: 3)

                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(DriftTheme.statusGradient(for: ts.score))
                        .frame(width: geo.size.width * CGFloat(ts.score) / 100, height: 3)
                }
            }
            .frame(height: 3)

            // Explanation
            Text(ts.explanation)
                .font(.system(size: 12, weight: .regular))
                .foregroundStyle(DriftTheme.Text.secondary)
                .lineSpacing(3)

            // Reward/penalty detail
            HStack(spacing: 16) {
                if !ts.topReward.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundStyle(DriftTheme.Aligned.solid)
                        Text(ts.topReward)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(DriftTheme.Text.tertiary)
                    }
                }
                if !ts.topPenalty.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.down.right")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundStyle(DriftTheme.Drifting.solid)
                        Text(ts.topPenalty)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(DriftTheme.Text.tertiary)
                    }
                }
            }
        }
        .padding(DriftTheme.Spacing.md)
        .glassCard(glow: ts.score >= 70 ? .aligned : ts.score < 40 ? .drift : .none)
    }

    // MARK: - Insights

    private var insightCards: some View {
        VStack(spacing: 16) {
            InsightCardView(
                title: "Strongest Signal",
                content: insights.positiveDriver,
                variant: .positive,
                icon: "arrow.up.right.circle"
            )

            InsightCardView(
                title: "Drift Factor",
                content: insights.driftFactor,
                variant: .negative,
                icon: "arrow.down.right.circle"
            )

            InsightCardView(
                title: "Reflection",
                content: insights.reflectiveInsight,
                variant: .neutral,
                icon: "bubble.left.and.text.bubble.right"
            )
        }
    }
}
