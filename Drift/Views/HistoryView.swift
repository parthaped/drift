import SwiftUI

struct HistoryView: View {
    let historyStore: HistoryStore
    let onBack: () -> Void
    let onStartOver: () -> Void

    @StateObject private var vm = HistoryViewModel()
    @State private var appeared = false

    var body: some View {
        ZStack {
            DriftTheme.Background.primary
                .ignoresSafeArea()

            VStack(spacing: 0) {
                DriftHeaderView(onBack: onBack)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: DriftTheme.Spacing.md) {
                        titleSection
                        trendChart
                        historyList
                        trendInsight

                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal, 24)
                }

                GlowButton(title: "Start Over", style: .secondary) { onStartOver() }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 32)
            }
        }
        .onAppear {
            vm.load(from: historyStore)
            withAnimation(.easeOut(duration: 0.8)) { appeared = true }
        }
    }

    // MARK: - Title

    private var titleSection: some View {
        VStack(spacing: 12) {
            Text("Recent Signals")
                .font(DriftTheme.Typography.screenTitle)
                .tracking(-0.3)
                .foregroundStyle(DriftTheme.Text.primary)

            Text("Your trajectory over time")
                .font(.system(size: 14))
                .foregroundStyle(DriftTheme.Text.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 32)
        .opacity(appeared ? 1 : 0)
    }

    // MARK: - Trend Chart

    private var trendChart: some View {
        Group {
            if !vm.entries.isEmpty {
                VStack(alignment: .leading, spacing: 16) {
                    if let avg = vm.weeklyAverage {
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text("\(avg)")
                                .font(DriftTheme.Typography.metricValue)
                                .foregroundStyle(DriftTheme.statusColor(for: avg))
                                .monospacedDigit()
                            Text("weekly average")
                                .font(DriftTheme.Typography.caption)
                                .foregroundStyle(DriftTheme.Text.tertiary)
                        }
                    }

                    trendLine
                }
                .padding(24)
                .glassCard()
            }
        }
        .opacity(appeared ? 1 : 0)
    }

    private var trendLine: some View {
        GeometryReader { geo in
            let entries = vm.entries.reversed()
            let count = entries.count
            guard count > 0 else { return AnyView(EmptyView()) }
            let spacing = count > 1 ? geo.size.width / CGFloat(count - 1) : geo.size.width / 2

            return AnyView(
                ZStack {
                    if count > 1 {
                        Path { path in
                            for (i, entry) in entries.enumerated() {
                                let x = CGFloat(i) * spacing
                                let y = (1 - CGFloat(entry.score) / 100) * geo.size.height
                                if i == 0 { path.move(to: CGPoint(x: x, y: y)) }
                                else { path.addLine(to: CGPoint(x: x, y: y)) }
                            }
                        }
                        .stroke(
                            LinearGradient(
                                colors: [Color(hex: "cf6bff"), Color(hex: "8b7fff"), Color(hex: "4a9eff")],
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                            style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
                        )
                    }

                    ForEach(Array(entries.enumerated()), id: \.element.id) { i, entry in
                        let x = count > 1 ? CGFloat(i) * spacing : geo.size.width / 2
                        let y = (1 - CGFloat(entry.score) / 100) * geo.size.height

                        VStack(spacing: 4) {
                            Text("\(entry.score)")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(DriftTheme.statusColor(for: entry.score))
                                .monospacedDigit()

                            Circle()
                                .fill(DriftTheme.statusColor(for: entry.score))
                                .frame(width: 6, height: 6)
                                .shadow(color: DriftTheme.statusColor(for: entry.score).opacity(0.5), radius: 6)
                        }
                        .position(x: x, y: y - 12)
                    }
                }
            )
        }
        .frame(height: 80)
        .padding(.vertical, 8)
    }

    // MARK: - History List

    private var historyList: some View {
        VStack(spacing: 12) {
            if vm.entries.isEmpty {
                VStack(spacing: 12) {
                    Text("No history yet")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(DriftTheme.Text.secondary)
                    Text("Complete a full alignment cycle to start building your trajectory.")
                        .font(DriftTheme.Typography.caption)
                        .foregroundStyle(DriftTheme.Text.tertiary)
                        .multilineTextAlignment(.center)
                }
                .padding(40)
                .frame(maxWidth: .infinity)
                .glassCard()
            } else {
                ForEach(vm.entries) { entry in
                    entryRow(entry)
                }
            }
        }
        .opacity(appeared ? 1 : 0)
    }

    private func entryRow(_ entry: HistoryEntry) -> some View {
        VStack(spacing: 12) {
            HStack {
                Text(entry.shortDay)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(DriftTheme.Text.primary)
                Spacer()
                HStack(spacing: 12) {
                    Text("\(entry.score)")
                        .font(.system(size: 18, weight: .light))
                        .foregroundStyle(DriftTheme.statusColor(for: entry.score))
                        .monospacedDigit()
                    StatusBadgeView(label: entry.statusLabel, score: entry.score)
                }
            }

            Divider()
                .overlay(DriftTheme.Neutral.border)

            Text("\u{201C}\(entry.poem)\u{201D}")
                .font(.system(size: 13, weight: .regular))
                .italic()
                .foregroundStyle(DriftTheme.Text.secondary)
                .lineSpacing(4)
        }
        .padding(DriftTheme.Spacing.md)
        .glassCard()
    }

    // MARK: - Trend Insight

    private var trendInsight: some View {
        Group {
            if !vm.entries.isEmpty {
                InsightCardView(
                    title: "Weekly Pattern",
                    content: vm.trendInsight,
                    variant: .neutral,
                    icon: "📈"
                )
            }
        }
        .opacity(appeared ? 1 : 0)
    }
}
