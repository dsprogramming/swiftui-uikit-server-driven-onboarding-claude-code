import SwiftUI

/// Fills the width it is offered, so stacked actions stay equally wide whatever their titles say.
public struct PrimaryButton: View {
    private let title: String
    private let isEnabled: Bool
    private let isInProgress: Bool
    private let action: () -> Void

    /// - Parameter isInProgress: The action is running, so the button shows it and cannot be pressed again.
    public init(title: String, isEnabled: Bool = true, isInProgress: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.isEnabled = isEnabled
        self.isInProgress = isInProgress
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.betweenSections) {
                if isInProgress {
                    ProgressView()
                        .tint(ColorToken.buttonDisabledText.color)
                        .accessibilityHidden(true)
                }
                Text(title)
            }
        }
        .buttonStyle(ActionButtonStyle(role: .primary))
        .disabled(!isEnabled || isInProgress)
    }
}
