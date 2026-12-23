import SwiftUI

/// One statement with an icon, used inside an `InfoCard`.
public struct FeatureRow: View {
    private let title: String
    private let icon: Icon

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    public init(title: String, icon: Icon) {
        self.title = title
        self.icon = icon
    }

    public var body: some View {
        HStack(spacing: Spacing.iconToLabel) {
            if !dynamicTypeSize.isAccessibilitySize {
                IconCircle(icon, scale: .medium)
            }
            Text(title)
                .textStyle(.rowValue)
                .foregroundStyle(ColorToken.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(minHeight: Size.featureRow)
    }
}
