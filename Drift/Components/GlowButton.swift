import SwiftUI

struct GlowButton: View {
    let title: String
    var style: Style = .primary
    var size: Size = .lg
    var disabled: Bool = false
    var fullWidth: Bool = true
    let action: () -> Void

    enum Style {
        case primary, secondary, ghost
    }

    enum Size {
        case sm, md, lg

        var verticalPadding: CGFloat {
            switch self {
            case .sm: return 8
            case .md: return 12
            case .lg: return 16
            }
        }

        var fontSize: CGFloat {
            switch self {
            case .sm: return 13
            case .md: return 14
            case .lg: return 15
            }
        }

        var radius: CGFloat {
            switch self {
            case .sm: return DriftTheme.Radius.sm
            case .md: return DriftTheme.Radius.md
            case .lg: return DriftTheme.Radius.md
            }
        }
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: size.fontSize, weight: .regular))
                .tracking(0.5)
                .frame(maxWidth: fullWidth ? .infinity : nil)
                .padding(.horizontal, 24)
                .padding(.vertical, size.verticalPadding)
                .background(backgroundView)
                .clipShape(RoundedRectangle(cornerRadius: size.radius, style: .continuous))
                .overlay(borderOverlay)
                .foregroundStyle(textColor)
                .shadow(color: style == .primary && !disabled ? DriftTheme.Aligned.glow : .clear, radius: 15, y: 4)
        }
        .disabled(disabled)
        .opacity(disabled ? 0.35 : 1)
        .animation(.easeInOut(duration: 0.2), value: disabled)
    }

    @ViewBuilder
    private var backgroundView: some View {
        switch style {
        case .primary:
            LinearGradient(
                colors: [Color(hex: "4a9eff"), Color(hex: "5fcdff")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .secondary:
            DriftTheme.Background.glass
        case .ghost:
            Color.clear
        }
    }

    @ViewBuilder
    private var borderOverlay: some View {
        switch style {
        case .primary:
            RoundedRectangle(cornerRadius: size.radius, style: .continuous)
                .stroke(Color.clear, lineWidth: 0)
        case .secondary:
            RoundedRectangle(cornerRadius: size.radius, style: .continuous)
                .stroke(DriftTheme.Neutral.border, lineWidth: 1)
        case .ghost:
            RoundedRectangle(cornerRadius: size.radius, style: .continuous)
                .stroke(Color.clear, lineWidth: 0)
        }
    }

    private var textColor: Color {
        switch style {
        case .primary:   return .white
        case .secondary: return DriftTheme.Text.primary
        case .ghost:     return DriftTheme.Text.secondary
        }
    }
}
