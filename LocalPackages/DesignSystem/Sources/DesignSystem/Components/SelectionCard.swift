import SwiftUI

/// A selectable row with an icon, a label that may wrap, and a selection mark.
public struct SelectionCard: View {
    private let title: String
    private let icon: Icon
    private let isSelected: Bool
    private let action: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(title: String, icon: Icon, isSelected: Bool, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.isSelected = isSelected
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.iconToLabel) {
                // The icon repeats the label, so at accessibility sizes the words get its room.
                if !dynamicTypeSize.isAccessibilitySize {
                    IconCircle(icon, scale: .large, isSelected: isSelected)
                }
                Text(title)
                    .textStyle(.cardLabel)
                    .foregroundStyle(ColorToken.textPrimary)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                SelectionMark(isSelected: isSelected)
            }
            .padding(.leading, Spacing.cardLeading)
            .padding(.trailing, Spacing.cardTrailing)
            .padding(.vertical, Spacing.cardRowsVertical)
            .outlinedCard(isHighlighted: isSelected)
        }
        .buttonStyle(PressedCardStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .animation(reduceMotion ? nil : .easeOut(duration: Motion.selection), value: isSelected)
    }
}

private struct PressedCardStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? Motion.pressedOpacity : 1)
    }
}
