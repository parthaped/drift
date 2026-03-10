import SwiftUI

struct MetricCardView: View {
    let value: String
    var unit: String? = nil
    let label: String
    var sublabel: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(DriftTheme.Typography.metricValue)
                    .foregroundStyle(DriftTheme.Text.primary)
                    .monospacedDigit()
                if let unit {
                    Text(unit)
                        .font(DriftTheme.Typography.caption)
                        .foregroundStyle(DriftTheme.Text.tertiary)
                }
            }
            Text(label)
                .font(DriftTheme.Typography.caption)
                .foregroundStyle(DriftTheme.Text.secondary)
            if let sublabel {
                Text(sublabel)
                    .font(DriftTheme.Typography.micro)
                    .foregroundStyle(DriftTheme.Text.tertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(DriftTheme.Spacing.md)
        .glassCard()
    }
}
