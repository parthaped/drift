import SwiftUI

struct ProgressIndicatorView: View {
    let currentStep: Int
    let totalSteps: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<totalSteps, id: \.self) { index in
                Capsule()
                    .fill(fillColor(for: index))
                    .frame(
                        width: index == currentStep ? 32 : 12,
                        height: 2
                    )
                    .animation(.easeInOut(duration: 0.3), value: currentStep)
            }
        }
    }

    private func fillColor(for index: Int) -> some ShapeStyle {
        if index == currentStep {
            return AnyShapeStyle(
                LinearGradient(
                    colors: [Color(hex: "4a9eff"), Color(hex: "5fcdff")],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
        } else if index < currentStep {
            return AnyShapeStyle(Color(hex: "4a9eff").opacity(0.6))
        } else {
            return AnyShapeStyle(DriftTheme.Neutral.border)
        }
    }
}
