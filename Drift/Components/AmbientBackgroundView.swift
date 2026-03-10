import SwiftUI

struct AmbientBackgroundView: View {
    var topGlow: Bool = true

    @State private var phase: CGFloat = 0

    var body: some View {
        ZStack {
            DriftTheme.Background.primary
                .ignoresSafeArea()

            if topGlow {
                RadialGradient(
                    colors: [
                        Color(red: 109/255, green: 211/255, blue: 255/255).opacity(0.04),
                        .clear
                    ],
                    center: .top,
                    startRadius: 0,
                    endRadius: 400
                )
                .ignoresSafeArea()
                .opacity(0.8 + phase * 0.2)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 6).repeatForever(autoreverses: true)) {
                phase = 1
            }
        }
    }
}
