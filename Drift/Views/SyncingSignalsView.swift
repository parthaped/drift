import SwiftUI
import DeviceActivity

struct SyncingSignalsView: View {
    let deviceService: DeviceActivityService
    let onComplete: (BehavioralSummary) -> Void

    @State private var currentStep = -1
    @State private var completed = false
    @State private var noData = false
    @State private var glowPhase: CGFloat = 0

    private let steps: [(icon: String, label: String)] = [
        ("clock", "Screen Time"),
        ("apps.iphone", "App Usage"),
        ("moon.stars", "Sleep Window"),
        ("rectangle.stack", "Focus Sessions"),
        ("hand.tap", "Pickup Behavior"),
    ]

    var body: some View {
        ZStack {
            DriftTheme.Background.primary
                .ignoresSafeArea()

            RadialGradient(
                colors: [
                    Color(hex: "4a9eff").opacity(0.15 + glowPhase * 0.05),
                    .clear
                ],
                center: .center,
                startRadius: 0,
                endRadius: 300
            )
            .ignoresSafeArea()
            .opacity(0.3)

            // Embed DeviceActivityReport to trigger the extension's data processing.
            // The extension writes real Screen Time data to the shared App Group container.
            DeviceActivityReport(
                DeviceActivityReport.Context(rawValue: "DriftTotalActivity"),
                filter: deviceService.todayFilter
            )
            .frame(width: 1, height: 1)
            .opacity(0.01)

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 48) {
                    GlowingOrbView(variant: .aligned, size: .md)
                        .scaleEffect(1 + glowPhase * 0.05)
                        .opacity(0.8 + glowPhase * 0.2)

                    VStack(spacing: 12) {
                        Text("Reading your signals")
                            .font(.system(size: 22, weight: .light))
                            .tracking(0.3)
                            .foregroundStyle(DriftTheme.Text.primary)

                        Text("Analyzing behavioral patterns")
                            .font(.system(size: 13, weight: .regular))
                            .tracking(1)
                            .textCase(.uppercase)
                            .foregroundStyle(DriftTheme.Text.secondary)
                    }

                    VStack(spacing: 16) {
                        ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                            syncRow(
                                icon: step.icon,
                                label: step.label,
                                state: stepState(for: index)
                            )
                        }
                    }
                    .padding(.horizontal, 48)
                }

                Spacer()

                if noData {
                    noDataView
                } else if completed {
                    GlowButton(title: "Continue") {
                        if let summary = deviceService.currentSummary {
                            onComplete(summary)
                        }
                    }
                    .padding(.horizontal, 24)
                    .transition(.opacity.combined(with: .offset(y: 20)))
                }

                Spacer().frame(height: 32)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
                glowPhase = 1
            }
        }
        .task {
            await runSyncSequence()
        }
    }

    private func runSyncSequence() async {
        for i in 0..<steps.count {
            withAnimation(.easeInOut(duration: 0.3)) {
                currentStep = i
            }
            try? await Task.sleep(for: .milliseconds(Int.random(in: 500...900)))
        }

        let summary = await deviceService.syncToday()

        withAnimation(.easeInOut(duration: 0.4)) {
            currentStep = steps.count
            if summary != nil {
                completed = true
            } else {
                noData = true
            }
        }
    }

    private var noDataView: some View {
        VStack(spacing: 16) {
            VStack(spacing: 8) {
                Text("No behavioral data available")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(DriftTheme.Text.secondary)
                Text("Screen Time access may not be authorized, or no usage data has been recorded today. Make sure Screen Time is enabled in Settings.")
                    .font(.system(size: 13))
                    .foregroundStyle(DriftTheme.Text.tertiary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }
            .padding(.horizontal, 40)
        }
        .transition(.opacity)
    }

    private enum StepState { case pending, active, done }

    private func stepState(for index: Int) -> StepState {
        if completed || noData { return .done }
        if index < currentStep { return .done }
        if index == currentStep { return .active }
        return .pending
    }

    private func syncRow(icon: String, label: String, state: StepState) -> some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        state == .done
                            ? Color(hex: "4a9eff").opacity(0.15)
                            : state == .active
                                ? Color(hex: "8b7fff").opacity(0.15)
                                : DriftTheme.Background.surface
                    )
                    .frame(width: 36, height: 36)

                if state == .done {
                    Image(systemName: "checkmark")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Color(hex: "5fcdff"))
                } else if state == .active {
                    ProgressView()
                        .tint(Color(hex: "8b7fff"))
                        .scaleEffect(0.7)
                } else {
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .light))
                        .foregroundStyle(DriftTheme.Text.tertiary)
                }
            }

            Text(label)
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(
                    state == .done
                        ? DriftTheme.Text.secondary
                        : state == .active
                            ? DriftTheme.Text.primary
                            : DriftTheme.Text.tertiary
                )

            Spacer()
        }
        .animation(.easeInOut(duration: 0.3), value: state == .done)
    }
}
