import SwiftUI

enum DriftTheme {

    // MARK: - Background Colors

    enum Background {
        static let primary   = Color(hex: "0a0a0f")
        static let secondary = Color(hex: "0f0f16")
        static let surface   = Color(red: 20/255, green: 20/255, blue: 28/255).opacity(0.6)
        static let glass     = Color(red: 30/255, green: 30/255, blue: 42/255).opacity(0.3)
    }

    // MARK: - Text Colors

    enum Text {
        static let primary   = Color(hex: "f8f8fa")
        static let secondary = Color(hex: "9a9aa8")
        static let tertiary  = Color(hex: "5a5a68")
    }

    // MARK: - Accent Colors

    enum Accent {
        static let blue   = Color(hex: "4a9eff")
        static let cyan   = Color(hex: "5fcdff")
        static let violet = Color(hex: "8b7fff")

        static let primaryGradient = LinearGradient(
            colors: [blue, cyan],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static let horizontalGradient = LinearGradient(
            colors: [blue, cyan],
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    // MARK: - State Colors (Aligned / Unsteady / Drifting)

    enum Aligned {
        static let glow   = Color(red: 109/255, green: 211/255, blue: 255/255).opacity(0.12)
        static let border = Color(red: 109/255, green: 211/255, blue: 255/255).opacity(0.2)
        static let solid  = Color(hex: "4a9eff")
        static let color1 = Color(hex: "5fcdff")
        static let color2 = Color(hex: "4a9eff")

        static let gradient = LinearGradient(
            colors: [color1, color2],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    enum Unsteady {
        static let glow   = Color(red: 139/255, green: 127/255, blue: 255/255).opacity(0.12)
        static let border = Color(red: 139/255, green: 127/255, blue: 255/255).opacity(0.2)
        static let solid  = Color(hex: "8b7fff")
        static let color1 = Color(hex: "8b7fff")
        static let color2 = Color(hex: "5fcdff")

        static let gradient = LinearGradient(
            colors: [color1, color2],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    enum Drifting {
        static let glow   = Color(red: 207/255, green: 107/255, blue: 255/255).opacity(0.12)
        static let border = Color(red: 207/255, green: 107/255, blue: 255/255).opacity(0.2)
        static let solid  = Color(hex: "cf6bff")
        static let color1 = Color(hex: "cf6bff")
        static let color2 = Color(hex: "ff6b9d")

        static let gradient = LinearGradient(
            colors: [color1, color2],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    // MARK: - Neutral

    enum Neutral {
        static let border = Color.white.opacity(0.06)
        static let glow   = Color.white.opacity(0.03)
    }

    // MARK: - Category Gradients

    enum Category {
        static let socialMedia   = LinearGradient(colors: [Color(hex: "cf6bff"), Color(hex: "ff6b9d")], startPoint: .leading, endPoint: .trailing)
        static let entertainment = LinearGradient(colors: [Color(hex: "8b7fff"), Color(hex: "cf6bff")], startPoint: .leading, endPoint: .trailing)
        static let productivity  = LinearGradient(colors: [Color(hex: "4a9eff"), Color(hex: "5fcdff")], startPoint: .leading, endPoint: .trailing)
        static let messaging     = LinearGradient(colors: [Color(hex: "8b7fff"), Color(hex: "5fcdff")], startPoint: .leading, endPoint: .trailing)
        static let browsing      = LinearGradient(colors: [Color(hex: "6b7280"), Color(hex: "9a9aa8")], startPoint: .leading, endPoint: .trailing)
    }

    // MARK: - State Helpers

    static func statusColor(for score: Int) -> Color {
        if score >= 70 { return Aligned.solid }
        if score >= 40 { return Unsteady.solid }
        return Drifting.solid
    }

    static func statusColor1(for score: Int) -> Color {
        if score >= 70 { return Aligned.color1 }
        if score >= 40 { return Unsteady.color1 }
        return Drifting.color1
    }

    static func statusColor2(for score: Int) -> Color {
        if score >= 70 { return Aligned.color2 }
        if score >= 40 { return Unsteady.color2 }
        return Drifting.color2
    }

    static func statusGlow(for score: Int) -> Color {
        if score >= 70 { return Aligned.glow }
        if score >= 40 { return Unsteady.glow }
        return Drifting.glow
    }

    static func statusBorder(for score: Int) -> Color {
        if score >= 70 { return Aligned.border }
        if score >= 40 { return Unsteady.border }
        return Drifting.border
    }

    static func statusGradient(for score: Int) -> LinearGradient {
        if score >= 70 { return Aligned.gradient }
        if score >= 40 { return Unsteady.gradient }
        return Drifting.gradient
    }

    static func statusLabel(for score: Int) -> String {
        if score >= 70 { return "Aligned" }
        if score >= 40 { return "Unsteady" }
        return "Drifting"
    }

    static func statusVariant(for score: Int) -> String {
        if score >= 70 { return "aligned" }
        if score >= 40 { return "unsteady" }
        return "drifting"
    }

    // MARK: - Typography (light/elegant per reference)

    enum Typography {
        static let heroTitle     = Font.system(size: 48, weight: .light, design: .default)
        static let screenTitle   = Font.system(size: 24, weight: .light, design: .default)
        static let sectionLabel  = Font.system(size: 11, weight: .medium, design: .default)
        static let body          = Font.system(size: 14, weight: .regular, design: .default)
        static let bodyLight     = Font.system(size: 14, weight: .light, design: .default)
        static let caption       = Font.system(size: 12, weight: .regular, design: .default)
        static let micro         = Font.system(size: 10, weight: .medium, design: .default)
        static let scoreLarge    = Font.system(size: 64, weight: .light, design: .default)
        static let scoreLabel    = Font.system(size: 12, weight: .medium, design: .default)
        static let metricValue   = Font.system(size: 18, weight: .light, design: .rounded)
    }

    // MARK: - Spacing

    enum Spacing {
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 20
        static let lg: CGFloat = 32
        static let xl: CGFloat = 48
    }

    // MARK: - Radii

    enum Radius {
        static let sm: CGFloat = 16
        static let md: CGFloat = 20
        static let lg: CGFloat = 28
        static let xl: CGFloat = 40
    }
}

// MARK: - Color Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: UInt64
        switch hex.count {
        case 6:
            (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (0, 0, 0)
        }
        self.init(red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255)
    }
}

// MARK: - Glass Card Modifier

struct GlassCard: ViewModifier {
    var glow: GlassGlow = .none

    enum GlassGlow {
        case none, aligned, drift
    }

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: DriftTheme.Radius.md, style: .continuous)
                    .fill(.ultraThinMaterial.opacity(0.15))
                    .background(
                        RoundedRectangle(cornerRadius: DriftTheme.Radius.md, style: .continuous)
                            .fill(DriftTheme.Background.glass)
                    )
            )
            .clipShape(RoundedRectangle(cornerRadius: DriftTheme.Radius.md, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: DriftTheme.Radius.md, style: .continuous)
                    .stroke(borderColor, lineWidth: 1)
            )
            .shadow(color: glowColor, radius: 20)
    }

    private var borderColor: Color {
        switch glow {
        case .none:    return DriftTheme.Neutral.border
        case .aligned: return DriftTheme.Aligned.border
        case .drift:   return DriftTheme.Drifting.border
        }
    }

    private var glowColor: Color {
        switch glow {
        case .none:    return .clear
        case .aligned: return DriftTheme.Aligned.glow
        case .drift:   return DriftTheme.Drifting.glow
        }
    }
}

extension View {
    func glassCard(glow: GlassCard.GlassGlow = .none) -> some View {
        modifier(GlassCard(glow: glow))
    }
}
