import SwiftUI

struct InsightCardView: View {
    let title: String
    let content: String
    var variant: Variant = .neutral
    var icon: String? = nil

    enum Variant {
        case positive, negative, neutral

        var glow: GlassCard.GlassGlow {
            switch self {
            case .positive: return .aligned
            case .negative: return .drift
            case .neutral:  return .none
            }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 13, weight: .light))
                        .foregroundStyle(iconColor)
                }
                Text(title.uppercased())
                    .font(.system(size: 11, weight: .medium))
                    .tracking(2)
                    .foregroundStyle(DriftTheme.Text.tertiary)
            }

            Text(content)
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(DriftTheme.Text.primary)
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(DriftTheme.Spacing.md)
        .glassCard(glow: variant.glow)
    }

    private var iconColor: Color {
        switch variant {
        case .positive: return DriftTheme.Aligned.solid
        case .negative: return DriftTheme.Drifting.solid
        case .neutral:  return DriftTheme.Unsteady.solid
        }
    }
}
