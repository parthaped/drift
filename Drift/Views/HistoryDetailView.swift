import SwiftUI

struct HistoryDetailView: View {
    let snapshot: DailyBehaviorSnapshot
    let onBack: () -> Void

    @State private var appeared = false

    private var summary: BehavioralSummary { snapshot.summary }
    private var result: AlignmentResult { snapshot.result }
    private var insights: GeneratedInsights { snapshot.insights }
    private var traits: [FutureTrait] {
        snapshot.traits.compactMap { FutureTrait(rawValue: $0) }
    }

    var body: some View {
        ZStack {
            DriftTheme.Background.primary
                .ignoresSafeArea()

            RadialGradient(
                colors: [DriftTheme.statusGlow(for: result.score), .clear],
                center: UnitPoint(x: 0.5, y: 0.25),
                startRadius: 0,
                endRadius: 300
            )
            .ignoresSafeArea()
            .opacity(0.4)

            VStack(spacing: 0) {
                DriftHeaderView(onBack: onBack)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 28) {

                        // Date header
                        VStack(spacing: 8) {
                            Text(snapshot.formattedDate)
                                .font(DriftTheme.Typography.screenTitle)
                                .tracking(-0.3)
                                .foregroundStyle(DriftTheme.Text.primary)

                            HStack(spacing: 8) {
                                ForEach(traits) { trait in
                                    Text(trait.rawValue)
                                        .font(.system(size: 10, weight: .medium))
                                        .foregroundStyle(DriftTheme.Accent.cyan)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 3)
                                        .background(DriftTheme.Accent.blue.opacity(0.1))
                                        .clipShape(Capsule())
                                }
                            }
                        }
                        .padding(.top, 24)
                        .opacity(appeared ? 1 : 0)

                        // Score ring
                        VStack(spacing: 16) {
                            AlignmentRingView(score: result.score)
                            StatusBadgeView(label: result.statusLabel, score: result.score)
                        }
                        .opacity(appeared ? 1 : 0)

                        // Poem
                        Text("\u{201C}\(insights.poem)\u{201D}")
                            .font(.system(size: 14, weight: .light))
                            .italic()
                            .foregroundStyle(DriftTheme.Text.tertiary)
                            .lineSpacing(4)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 16)
                            .opacity(appeared ? 1 : 0)

                        // Time composition
                        timeCompositionCard
                            .opacity(appeared ? 1 : 0)

                        // Metrics grid
                        metricsGrid
                            .opacity(appeared ? 1 : 0)

                        // Top apps
                        topAppsCard
                            .opacity(appeared ? 1 : 0)

                        // Trait breakdown
                        if !result.traitScores.isEmpty {
                            traitBreakdownSection
                                .opacity(appeared ? 1 : 0)
                        }

                        // Insights
                        insightCards
                            .opacity(appeared ? 1 : 0)

                        // Narrative
                        VStack(alignment: .leading, spacing: 8) {
                            Text("THE DAY'S SHAPE")
                                .font(.system(size: 11, weight: .medium))
                                .tracking(2)
                                .foregroundStyle(DriftTheme.Text.tertiary)
                            Text(insights.narrative)
                                .font(.system(size: 13, weight: .regular))
                                .foregroundStyle(DriftTheme.Text.secondary)
                                .lineSpacing(5)
                        }
                        .padding(DriftTheme.Spacing.md)
                        .glassCard()
                        .opacity(appeared ? 1 : 0)

                        Spacer(minLength: 60)
                    }
                    .padding(.horizontal, 24)
                }
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.7).delay(0.1)) { appeared = true }
        }
    }

    // MARK: - Time Composition

    private var timeCompositionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("TIME COMPOSITION")
                .font(.system(size: 11, weight: .medium))
                .tracking(2)
                .foregroundStyle(DriftTheme.Text.tertiary)

            GeometryReader { geo in
                let total = max(1, CGFloat(summary.totalScreenMinutes))
                HStack(spacing: 2) {
                    compositionBar(minutes: summary.productiveMinutes, total: total, width: geo.size.width, gradient: DriftTheme.Category.productivity)
                    compositionBar(minutes: summary.socialMediaMinutes, total: total, width: geo.size.width, gradient: DriftTheme.Category.socialMedia)
                    compositionBar(minutes: summary.entertainmentMinutes, total: total, width: geo.size.width, gradient: DriftTheme.Category.entertainment)
                    compositionBar(minutes: summary.messagingMinutes, total: total, width: geo.size.width, gradient: DriftTheme.Category.messaging)
                }
            }
            .frame(height: 6)
            .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))

            HStack(spacing: 14) {
                legendDot("Productive", DriftTheme.Category.productivity)
                legendDot("Social", DriftTheme.Category.socialMedia)
                legendDot("Entertainment", DriftTheme.Category.entertainment)
                legendDot("Messaging", DriftTheme.Category.messaging)
            }

            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(summary.formattedScreenTime)
                    .font(DriftTheme.Typography.metricValue)
                    .foregroundStyle(DriftTheme.Text.primary)
                Text("total screen time")
                    .font(DriftTheme.Typography.caption)
                    .foregroundStyle(DriftTheme.Text.tertiary)
            }
            .padding(.top, 4)
        }
        .padding(DriftTheme.Spacing.md)
        .glassCard()
    }

    @ViewBuilder
    private func compositionBar(minutes: Int, total: CGFloat, width: CGFloat, gradient: LinearGradient) -> some View {
        let frac = CGFloat(minutes) / total
        if frac > 0.01 {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(gradient)
                .frame(width: max(4, width * frac))
        }
    }

    private func legendDot(_ label: String, _ gradient: LinearGradient) -> some View {
        HStack(spacing: 5) {
            Circle().fill(gradient).frame(width: 5, height: 5)
            Text(label).font(DriftTheme.Typography.micro).foregroundStyle(DriftTheme.Text.tertiary)
        }
    }

    // MARK: - Metrics Grid

    private var metricsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            MetricCardView(
                value: "\(summary.focusSessions)",
                label: "focus sessions",
                sublabel: summary.focusSessions > 0 ? "longest: \(summary.longestFocusBlock)m" : "no deep focus"
            )
            MetricCardView(
                value: "\(summary.pickupCount)",
                label: "pickups",
                sublabel: "first: \(summary.firstPickupTime)"
            )
            MetricCardView(
                value: summary.lateNightMinutes > 0 ? formatMinutes(summary.lateNightMinutes) : "none",
                label: "late-night",
                sublabel: summary.lateNightMinutes > 0 ? "last: \(summary.lastActivityTime)" : "clean wind-down"
            )
            MetricCardView(
                value: summary.bedtime.isEmpty ? "—" : summary.bedtime,
                label: "wind-down",
                sublabel: summary.wakeTime.isEmpty ? nil : "wake: \(summary.wakeTime)"
            )
        }
    }

    // MARK: - Top Apps

    private var topAppsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("TOP APPS")
                .font(.system(size: 11, weight: .medium))
                .tracking(2)
                .foregroundStyle(DriftTheme.Text.tertiary)

            let sorted = summary.topApps.sorted { $0.minutes > $1.minutes }.prefix(6)
            ForEach(Array(sorted)) { app in
                HStack(spacing: 12) {
                    Text(app.displayName)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundStyle(DriftTheme.Text.secondary)
                        .frame(width: 72, alignment: .leading)

                    GeometryReader { geo in
                        let frac = CGFloat(app.minutes) / CGFloat(max(1, summary.totalScreenMinutes))
                        RoundedRectangle(cornerRadius: 2, style: .continuous)
                            .fill(gradientFor(app.category))
                            .frame(width: max(4, geo.size.width * frac * 2.5))
                    }
                    .frame(height: 4)

                    Text(formatMinutes(app.minutes))
                        .font(DriftTheme.Typography.micro)
                        .foregroundStyle(DriftTheme.Text.tertiary)
                        .monospacedDigit()
                }
            }
        }
        .padding(DriftTheme.Spacing.md)
        .glassCard()
    }

    private func gradientFor(_ cat: AppCategory) -> LinearGradient {
        switch cat {
        case .socialMedia:   return DriftTheme.Category.socialMedia
        case .entertainment: return DriftTheme.Category.entertainment
        case .productivity:  return DriftTheme.Category.productivity
        case .messaging:     return DriftTheme.Category.messaging
        case .browsing, .other: return DriftTheme.Category.browsing
        }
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

            Text(ts.explanation)
                .font(.system(size: 12, weight: .regular))
                .foregroundStyle(DriftTheme.Text.secondary)
                .lineSpacing(3)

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
