import SwiftUI

struct AuthorizationView: View {
    @StateObject private var vm = AuthorizationViewModel()
    let authService: ScreenTimeAuthorizationService
    let onBack: () -> Void
    let onAuthorized: () -> Void

    @State private var appeared = false

    private let features: [(icon: String, title: String, desc: String)] = [
        ("clock", "Screen Time", "See how your day was shaped by your device"),
        ("apps.iphone", "App Usage", "Understand which apps pulled your attention"),
        ("moon.stars", "Sleep Window", "Detect late-night patterns that affect recovery"),
        ("rectangle.stack", "Focus Sessions", "Measure sustained attention and depth"),
    ]

    var body: some View {
        ZStack {
            DriftTheme.Background.primary
                .ignoresSafeArea()

            VStack(spacing: 0) {
                DriftHeaderView(onBack: onBack)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 48) {
                        ProgressIndicatorView(currentStep: 1, totalSteps: 5)

                        VStack(spacing: 16) {
                            Image(systemName: "shield.checkered")
                                .font(.system(size: 36, weight: .light))
                                .foregroundStyle(DriftTheme.Accent.blue.opacity(0.6))

                            Text("Behavioral Signals")
                                .font(DriftTheme.Typography.screenTitle)
                                .tracking(-0.3)
                                .foregroundStyle(DriftTheme.Text.primary)

                            Text("Drift needs access to your device activity to read behavioral patterns. Everything stays on your device.")
                                .font(.system(size: 14))
                                .foregroundStyle(DriftTheme.Text.secondary)
                                .multilineTextAlignment(.center)
                                .lineSpacing(4)
                                .padding(.horizontal, 16)
                        }
                        .padding(.top, 32)
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 12)

                        VStack(spacing: 12) {
                            ForEach(features, id: \.title) { feature in
                                featureRow(icon: feature.icon, title: feature.title, description: feature.desc)
                            }
                        }
                        .opacity(appeared ? 1 : 0)

                        Spacer(minLength: 120)
                    }
                    .padding(.horizontal, 24)
                }

                // Bottom actions
                VStack(spacing: 12) {
                    GlowButton(
                        title: vm.isRequesting ? "Requesting..." : "Allow Access",
                        disabled: vm.isRequesting
                    ) {
                        Task {
                            await vm.requestAccess(using: authService)
                            if vm.isAuthorized { onAuthorized() }
                        }
                    }

                    GlowButton(title: "Continue Without", style: .ghost) {
                        onAuthorized()
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(0.1)) {
                appeared = true
            }
        }
        .alert("Access Denied", isPresented: $vm.showDeniedAlert) {
            Button("Continue Anyway") { onAuthorized() }
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
        } message: {
            Text("Screen Time access was denied. You can enable it in Settings to allow Drift to read your behavioral signals.")
        }
    }

    private func featureRow(icon: String, title: String, description: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .light))
                .foregroundStyle(DriftTheme.Accent.blue.opacity(0.6))
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(DriftTheme.Text.primary)
                Text(description)
                    .font(DriftTheme.Typography.caption)
                    .foregroundStyle(DriftTheme.Text.tertiary)
            }
            Spacer()
        }
        .padding(16)
        .glassCard()
    }
}
