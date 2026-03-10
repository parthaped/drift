import SwiftUI

struct TrajectoryCardView: View {
    let currentLabel: String
    let futureLabel: String

    @State private var lineScale: CGFloat = 0
    @State private var futureVisible = false

    var body: some View {
        VStack(spacing: 0) {
            // "Now" state
            HStack(alignment: .top, spacing: 16) {
                ZStack {
                    Circle()
                        .fill(DriftTheme.Background.surface)
                        .frame(width: 48, height: 48)
                        .overlay(
                            Circle().stroke(DriftTheme.Neutral.border, lineWidth: 1)
                        )
                    Text("◯")
                        .font(.system(size: 18))
                        .opacity(0.4)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("NOW")
                        .font(.system(size: 11, weight: .medium))
                        .tracking(2)
                        .foregroundStyle(DriftTheme.Text.tertiary)
                    Text(currentLabel)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundStyle(DriftTheme.Text.secondary)
                        .lineSpacing(4)
                }
                .padding(.top, 8)

                Spacer()
            }

            // Connecting line
            HStack {
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: "8b7fff").opacity(0.2),
                                Color(hex: "5fcdff").opacity(0.4)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 1, height: 64)
                    .scaleEffect(y: lineScale, anchor: .top)
                    .padding(.leading, 23.5)
                Spacer()
            }

            // "Becoming" state
            HStack(alignment: .top, spacing: 16) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(hex: "5fcdff").opacity(0.15),
                                    Color(hex: "4a9eff").opacity(0.2)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 48, height: 48)
                        .overlay(
                            Circle().stroke(DriftTheme.Aligned.border, lineWidth: 1)
                        )
                    Text("✦")
                        .font(.system(size: 18))
                }
                .opacity(futureVisible ? 1 : 0)
                .scaleEffect(futureVisible ? 1 : 0.8)

                VStack(alignment: .leading, spacing: 4) {
                    Text("BECOMING")
                        .font(.system(size: 11, weight: .medium))
                        .tracking(2)
                        .foregroundStyle(DriftTheme.Text.tertiary)
                    Text(futureLabel)
                        .font(.system(size: 14, weight: .light))
                        .foregroundStyle(DriftTheme.Text.primary)
                        .lineSpacing(4)
                }
                .padding(.top, 8)
                .opacity(futureVisible ? 1 : 0)
                .offset(x: futureVisible ? 0 : -10)

                Spacer()
            }
        }
        .padding(24)
        .glassCard()
        .onAppear {
            withAnimation(.easeOut(duration: 1.2).delay(0.3)) {
                lineScale = 1
            }
            withAnimation(.easeOut(duration: 0.8).delay(1.0)) {
                futureVisible = true
            }
        }
    }
}
