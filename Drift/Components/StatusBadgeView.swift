import SwiftUI

struct StatusBadgeView: View {
    let label: String
    let score: Int

    private var bg: Color {
        if score >= 70 { return Color(red: 109/255, green: 211/255, blue: 255/255).opacity(0.1) }
        if score >= 40 { return Color(red: 139/255, green: 127/255, blue: 255/255).opacity(0.1) }
        return Color(red: 207/255, green: 107/255, blue: 255/255).opacity(0.1)
    }

    private var borderColor: Color { DriftTheme.statusBorder(for: score) }
    private var textColor: Color { DriftTheme.statusColor(for: score) }

    var body: some View {
        Text(label.uppercased())
            .font(.system(size: 11, weight: .medium))
            .tracking(2)
            .foregroundStyle(textColor)
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
            .background(bg)
            .clipShape(RoundedRectangle(cornerRadius: DriftTheme.Radius.sm, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: DriftTheme.Radius.sm, style: .continuous)
                    .stroke(borderColor, lineWidth: 1)
            )
    }
}
