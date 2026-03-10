import SwiftUI

struct DriftHeaderView: View {
    var title: String? = nil
    var onBack: (() -> Void)? = nil

    var body: some View {
        HStack {
            // Back button
            if let onBack {
                Button(action: onBack) {
                    Circle()
                        .fill(Color(red: 35/255, green: 35/255, blue: 50/255).opacity(0.6))
                        .frame(width: 40, height: 40)
                        .overlay(
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .regular))
                                .foregroundStyle(DriftTheme.Text.primary)
                        )
                }
            } else {
                Spacer().frame(width: 40)
            }

            Spacer()

            if let title {
                Text(title)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(DriftTheme.Text.primary)
            }

            Spacer()

            Spacer().frame(width: 40)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
    }
}
