import SwiftUI

/// The shape and colours shared by the two full-width actions.
struct ActionButtonStyle: ButtonStyle {
    enum Role {
        case primary
        case secondary
    }

    let role: Role

    private static let smallestTitleScale = 0.75

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .textStyle(.button)
            .multilineTextAlignment(.center)
            // Two buttons may share a line, and a long title there shrinks slightly instead of wrapping.
            .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
            .minimumScaleFactor(Self.smallestTitleScale)
            .foregroundStyle(foreground)
            .padding(.horizontal, Spacing.infoCard)
            .padding(.vertical, Spacing.cardRowsVertical)
            .frame(maxWidth: .infinity, minHeight: Size.button)
            .background(background, in: RoundedRectangle(cornerRadius: Radius.button))
            .contentShape(RoundedRectangle(cornerRadius: Radius.button))
            .opacity(configuration.isPressed ? Motion.pressedOpacity : 1)
    }

    private var foreground: ColorToken {
        guard isEnabled else { return .buttonDisabledText }
        return role == .primary ? .buttonPrimaryText : .textPrimary
    }

    private var background: ColorToken {
        guard isEnabled else { return .buttonDisabled }
        return role == .primary ? .buttonPrimary : .card
    }
}
