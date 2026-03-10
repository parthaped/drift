import SwiftUI

struct GlowingOrbView: View {
    var variant: OrbVariant = .neutral
    var size: OrbSize = .md

    enum OrbVariant {
        case aligned, drift, neutral

        var primary: Color {
            switch self {
            case .aligned: return Color(hex: "5fcdff")
            case .drift:   return Color(hex: "cf6bff")
            case .neutral: return Color(hex: "8b7fff")
            }
        }
        var secondary: Color {
            switch self {
            case .aligned: return Color(hex: "4a9eff")
            case .drift:   return Color(hex: "ff6b9d")
            case .neutral: return Color(hex: "5fcdff")
            }
        }
        var glow: Color {
            switch self {
            case .aligned: return Color(red: 109/255, green: 211/255, blue: 255/255).opacity(0.15)
            case .drift:   return Color(red: 207/255, green: 107/255, blue: 255/255).opacity(0.15)
            case .neutral: return Color(red: 139/255, green: 127/255, blue: 255/255).opacity(0.15)
            }
        }
    }

    enum OrbSize: CGFloat {
        case sm = 80
        case md = 160
        case lg = 240
    }

    @State private var phase: CGFloat = 0

    var body: some View {
        let dim = size.rawValue
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [variant.glow, .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: dim * 0.3
                    )
                )
                .frame(width: dim, height: dim)
                .blur(radius: 40)
                .scaleEffect(1 + phase * 0.15)
                .opacity(0.4 + phase * 0.2)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [variant.primary, variant.secondary],
                        center: .center,
                        startRadius: 0,
                        endRadius: dim * 0.18
                    )
                )
                .frame(width: dim * 0.35, height: dim * 0.35)
                .blur(radius: 20)
                .scaleEffect(1 + phase * 0.08)
                .opacity(0.7 + phase * 0.2)
        }
        .frame(width: dim, height: dim)
        .onAppear {
            withAnimation(.easeInOut(duration: 5).repeatForever(autoreverses: true)) {
                phase = 1
            }
        }
    }
}
