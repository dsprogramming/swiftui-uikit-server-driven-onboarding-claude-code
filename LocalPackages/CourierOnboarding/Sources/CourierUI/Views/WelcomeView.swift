import DesignSystem
import SwiftUI

public struct WelcomeView: View {
    private let onContinue: () -> Void

    public init(onContinue: @escaping () -> Void) {
        self.onContinue = onContinue
    }

    public var body: some View {
        OnboardingScaffold(
            screen: .welcome,
            title: "Plan your delivery week",
            subtitle: "Choose how and where you want to work. You can adjust the plan before finishing."
        ) {
            VStack(alignment: .leading, spacing: Spacing.element) {
                Label("A setup driven by a versioned configuration", systemImage: "slider.horizontal.3")
                Label("No account or personal details required", systemImage: "person.crop.circle.badge.checkmark")
                Label("A practical weekly capacity estimate", systemImage: "map")
            }
            .font(.headline)
        } footer: {
            PrimaryButton(title: "Build my plan", action: onContinue)
                .accessibilityIdentifier(AccessibilityID.primaryAction)
        }
    }
}
