import DesignSystem
import SwiftUI

/// The message above the content of a step, or nothing when there is none.
struct StatusMessage: View {
    let status: StepStatus

    var body: some View {
        if let message = status.message {
            ErrorText(message)
                .accessibilityIdentifier(AccessibilityID.message)
        }
    }
}
