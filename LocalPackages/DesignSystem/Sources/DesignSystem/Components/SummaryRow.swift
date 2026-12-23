import SwiftUI

/// A label and its value, used inside an `InfoCard`. The value moves under the label when both do not fit on one line.
public struct SummaryRow: View {
    private let label: String
    private let value: String
    private let icon: Icon
    private let showsDivider: Bool

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    public init(label: String, value: String, icon: Icon, showsDivider: Bool = true) {
        self.label = label
        self.value = value
        self.icon = icon
        self.showsDivider = showsDivider
    }

    public var body: some View {
        HStack(spacing: Spacing.iconToLabelCompact) {
            if !dynamicTypeSize.isAccessibilitySize {
                IconCircle(icon, scale: .small)
            }
            LabelValueLayout(spacing: Spacing.iconToLabelCompact) {
                labelText
                valueText
            }
        }
        .frame(minHeight: Size.summaryRow)
        .overlay(alignment: .bottom) {
            if showsDivider {
                Rectangle()
                    .fill(ColorToken.divider)
                    .frame(height: Size.divider)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var labelText: some View {
        Text(label)
            .textStyle(.rowLabel)
            .foregroundStyle(ColorToken.textSecondary)
    }

    private var valueText: some View {
        Text(value)
            .textStyle(.rowValue)
            .foregroundStyle(ColorToken.textPrimary)
    }
}
