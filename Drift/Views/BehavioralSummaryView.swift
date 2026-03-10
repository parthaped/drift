import SwiftUI

struct BehavioralSummaryView: View {
    let summary: BehavioralSummary
    let onBack: () -> Void
    let onContinue: () -> Void

    @StateObject private var vm = BehavioralSummaryViewModel()
    @State private var appeared = false

    var body: some View {
        ZStack {
            DriftTheme.Background.primary
                .ignoresSafeArea()

            VStack(spacing: 0) {
                DriftHeaderView(onBack: onBack)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: DriftTheme.Spacing.md) {
                        ProgressIndicatorView(currentStep: 2, totalSteps: 5)

                        headerSection
                        timeCompositionCard
                        textureCards
                        topAppsCard
                        narrativeCard

                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal, 24)
                }

                GlowButton(title: "See Alignment") { onContinue() }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 32)
            }
        }
        .onAppear {
            vm.summary = summary
            withAnimation(.easeOut(duration: 0.8)) { appeared = true }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 12) {
            Text("Today's Shape")
                .font(DriftTheme.Typography.screenTitle)
                .tracking(-0.3)
                .foregroundStyle(DriftTheme.Text.primary)

            Text(vm.poem)
                .font(.system(size: 14, weight: .light))
                .foregroundStyle(DriftTheme.Text.tertiary)
                .lineSpacing(4)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 32)
        .opacity(appeared ? 1 : 0)
    }

    // MARK: - Time Composition

    private var timeCompositionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("TIME COMPOSITION")
                .font(.system(size: 11, weight: .medium))
                .tracking(2)
                .foregroundStyle(DriftTheme.Text.tertiary)

            GeometryReader { geo in
                HStack(spacing: 2) {
                    ForEach(vm.timeComposition, id: \.label) { segment in
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .fill(segment.gradient)
                            .frame(width: max(4, geo.size.width * segment.fraction))
                    }
                }
            }
            .frame(height: 6)
            .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))

            HStack(spacing: 16) {
                ForEach(vm.timeComposition, id: \.label) { segment in
                    HStack(spacing: 6) {
                        Circle()
                            .fill(segment.gradient)
                            .frame(width: 5, height: 5)
                        Text(segment.label)
                            .font(DriftTheme.Typography.micro)
                            .foregroundStyle(DriftTheme.Text.tertiary)
                    }
                }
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

    // MARK: - Texture Cards

    private var textureCards: some View {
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
                value: summary.lateNightMinutes > 0 ? formatMinutes(summary.lateNightMinutes) : "—",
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

            ForEach(vm.topApps) { app in
                appRow(app)
            }
        }
        .padding(DriftTheme.Spacing.md)
        .glassCard()
    }

    private func appRow(_ app: AppUsageRecord) -> some View {
        HStack(spacing: 12) {
            Text(app.displayName)
                .font(.system(size: 13, weight: .regular))
                .foregroundStyle(DriftTheme.Text.secondary)
                .frame(width: 72, alignment: .leading)

            GeometryReader { geo in
                let fraction = CGFloat(app.minutes) / CGFloat(max(1, summary.totalScreenMinutes))
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(gradientForCategory(app.category))
                    .frame(width: max(4, geo.size.width * fraction * 2.5))
            }
            .frame(height: 4)

            Text(formatMinutes(app.minutes))
                .font(DriftTheme.Typography.micro)
                .foregroundStyle(DriftTheme.Text.tertiary)
                .monospacedDigit()
        }
    }

    private func gradientForCategory(_ cat: AppCategory) -> LinearGradient {
        switch cat {
        case .socialMedia:   return DriftTheme.Category.socialMedia
        case .entertainment: return DriftTheme.Category.entertainment
        case .productivity:  return DriftTheme.Category.productivity
        case .messaging:     return DriftTheme.Category.messaging
        case .browsing:      return DriftTheme.Category.browsing
        case .other:         return DriftTheme.Category.browsing
        }
    }

    // MARK: - Narrative

    private var narrativeCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("THE DAY'S SHAPE")
                .font(.system(size: 11, weight: .medium))
                .tracking(2)
                .foregroundStyle(DriftTheme.Text.tertiary)

            Text(vm.narrative)
                .font(.system(size: 13, weight: .regular))
                .foregroundStyle(DriftTheme.Text.secondary)
                .lineSpacing(5)
        }
        .padding(DriftTheme.Spacing.md)
        .glassCard()
    }
}
