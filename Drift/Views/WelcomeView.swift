import SwiftUI

struct WelcomeView: View {
    let onBegin: () -> Void

    @State private var appeared = false

    var body: some View {
        ZStack {
            AmbientBackgroundView()

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 48) {
                    GlowingOrbView(variant: .neutral, size: .lg)

                    VStack(spacing: 16) {
                        Text("Drift")
                            .font(DriftTheme.Typography.heroTitle)
                            .tracking(-0.5)
                            .foregroundStyle(DriftTheme.Text.primary)

                        Text("An ambient identity interface")
                            .font(.system(size: 18, weight: .light))
                            .tracking(0.3)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(hex: "5fcdff"), Color(hex: "8b7fff")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    }

                    Text("Drift reads the shape of your digital day to reveal whether your habits align with the person you want to become.")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundStyle(DriftTheme.Text.tertiary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(6)
                        .padding(.horizontal, 16)
                        .frame(maxWidth: 300)
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 20)

                Spacer()
                Spacer()

                GlowButton(title: "Begin") {
                    onBegin()
                }
                .padding(.horizontal, 24)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 15)

                Spacer()
                    .frame(height: 32)
            }
            .padding(.horizontal, 24)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.0).delay(0.2)) {
                appeared = true
            }
        }
    }
}
