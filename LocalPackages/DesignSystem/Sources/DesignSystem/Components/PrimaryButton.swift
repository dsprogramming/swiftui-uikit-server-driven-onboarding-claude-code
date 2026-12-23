import SwiftUI

/// Fills the width it is offered, so stacked actions stay equally wide whatever their titles say.
public struct PrimaryButton: View {
    private let title: String
    private let isEnabled: Bool
    private let action: () -> Void

    public init(title: String, isEnabled: Bool = true, action: @escaping () -> Void) {
        self.title = title
        self.isEnabled = isEnabled
        self.action = action
    }

    public var body: some View {
        Button(title, action: action)
            .buttonStyle(ActionButtonStyle(role: .primary))
            .disabled(!isEnabled)
    }
}
