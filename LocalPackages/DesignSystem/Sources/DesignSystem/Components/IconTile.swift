import SwiftUI

/// An icon above a short label. A row of tiles shares its width equally.
public struct IconTile: View {
    private let title: String
    private let icon: Icon

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    public init(title: String, icon: Icon) {
        self.title = title
        self.icon = icon
    }

    public var body: some View {
        VStack(spacing: Spacing.labelToField) {
            IconCircle(icon, scale: .medium)
            Text(title)
                .textStyle(.smallLabel)
                .foregroundStyle(ColorToken.textPrimary)
                .multilineTextAlignment(.center)
                // A tile is narrow, so a long word shrinks slightly instead of breaking in the middle.
                .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                .minimumScaleFactor(Self.smallestLabelScale)
                .padding(.horizontal, Spacing.noteInset)
        }
        .frame(maxWidth: .infinity)
    }

    private static let smallestLabelScale = 0.8
}
