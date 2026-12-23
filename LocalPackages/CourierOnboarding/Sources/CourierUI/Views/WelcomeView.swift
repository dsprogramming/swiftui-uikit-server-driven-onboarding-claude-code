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
            subtitle: "Choose how and where you want to work. You can adjust the plan before finishing.",
            picture: ScreenPicture(scene: .movingParcel, inColumn: .illustration(.welcome, .underStatusBar)),
            density: .compact,
            isFirstInStack: true
        ) {
            InfoCard {
                VStack(spacing: 0) {
                    FeatureRow(title: "A setup driven by a versioned configuration", icon: .sliders)
                    FeatureRow(title: "No account or personal details required", icon: .privacy)
                    FeatureRow(title: "A practical weekly capacity estimate", icon: .map)
                }
            }
        } footer: {
            PrimaryButton(title: "Build my plan", action: onContinue)
                .accessibilityIdentifier(AccessibilityID.primaryAction)
        }
    }
}
