import SwiftUI

struct AlignmentRingView: View {
    let score: Int

    @State private var displayScore: Int = 0
    @State private var animatedProgress: CGFloat = 0
    @State private var glowPhase: CGFloat = 0

    private let radius: CGFloat = 84
    private var color1: Color { DriftTheme.statusColor1(for: score) }
    private var color2: Color { DriftTheme.statusColor2(for: score) }
    private var glowColor: Color { DriftTheme.statusGlow(for: score) }

    var body: some View {
        ZStack {
            // Ambient glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [glowColor, .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 150
                    )
                )
                .frame(width: 288, height: 288)
                .scaleEffect(1 + glowPhase * 0.05)
                .opacity(0.3 + glowPhase * 0.2)

            // Background ring
            Circle()
                .stroke(DriftTheme.Background.surface, lineWidth: 2)
                .frame(width: radius * 2, height: radius * 2)

            // Progress ring
            Circle()
                .trim(from: 0, to: animatedProgress)
                .stroke(
                    AngularGradient(
                        colors: [color1, color2, color1],
                        center: .center,
                        startAngle: .degrees(-90),
                        endAngle: .degrees(270)
                    ),
                    style: StrokeStyle(lineWidth: 2, lineCap: .round)
                )
                .frame(width: radius * 2, height: radius * 2)
                .rotationEffect(.degrees(-90))
                .shadow(color: color1.opacity(0.3), radius: 8)

            // Score text with gradient
            VStack(spacing: 0) {
                Text("\(displayScore)")
                    .font(DriftTheme.Typography.scoreLarge)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [color1, color2],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .monospacedDigit()
                    .contentTransition(.numericText())
            }
        }
        .frame(width: 288, height: 288)
        .onAppear {
            animateIn()
            withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
                glowPhase = 1
            }
        }
    }

    private func animateIn() {
        withAnimation(.easeOut(duration: 2).delay(0.3)) {
            animatedProgress = CGFloat(score) / 100
        }

        let steps = max(1, score)
        let interval = 1.0 / Double(steps)
        for i in 0...steps {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8 + Double(i) * interval) {
                displayScore = min(i, score)
            }
        }
    }
}
