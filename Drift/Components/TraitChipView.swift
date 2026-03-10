import SwiftUI

struct TraitChipView: View {
    let trait: FutureTrait
    let isSelected: Bool
    var isDisabled: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: { if !isDisabled { action() } }) {
            Text(trait.rawValue)
                .font(.system(size: 14, weight: .regular))
                .tracking(0.3)
                .fixedSize(horizontal: true, vertical: false)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(backgroundView)
                .clipShape(RoundedRectangle(cornerRadius: DriftTheme.Radius.sm, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: DriftTheme.Radius.sm, style: .continuous)
                        .stroke(borderColor, lineWidth: 1)
                )
                .foregroundStyle(textColor)
                .shadow(color: isSelected && !isDisabled ? DriftTheme.Aligned.glow : .clear, radius: 10)
        }
        .buttonStyle(.plain)
        .opacity(isDisabled ? 0.4 : 1)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }

    @ViewBuilder
    private var backgroundView: some View {
        if isDisabled {
            DriftTheme.Background.surface
        } else if isSelected {
            LinearGradient(
                colors: [
                    Color(hex: "4a9eff").opacity(0.1),
                    Color(hex: "5fcdff").opacity(0.08)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        } else {
            DriftTheme.Background.glass
        }
    }

    private var borderColor: Color {
        if isDisabled { return DriftTheme.Neutral.border }
        return isSelected ? DriftTheme.Aligned.border : DriftTheme.Neutral.border
    }

    private var textColor: Color {
        if isDisabled { return DriftTheme.Text.tertiary }
        return isSelected ? DriftTheme.Text.primary : DriftTheme.Text.secondary
    }
}
