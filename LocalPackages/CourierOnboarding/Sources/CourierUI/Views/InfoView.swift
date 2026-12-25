import CourierDomain
import DesignSystem
import SwiftUI

/// A step that tells something and asks nothing.
struct InfoView: View {
    let step: FlowStep
    let content: InfoContent
    let isFirst: Bool
    let onContinue: () -> Void

    var body: some View {
        OnboardingScaffold(
            screen: .step(step.id.rawValue),
            title: step.title,
            subtitle: step.text,
            picture: ScreenPicture(step.picture),
            density: .compact,
            isFirstInStack: isFirst
        ) {
            if !content.points.isEmpty {
                InfoCard {
                    VStack(spacing: 0) {
                        ForEach(Array(content.points.enumerated()), id: \.offset) { _, point in
                            FeatureRow(title: point.title, icon: Icon(point.icon))
                        }
                    }
                }
            }
        } footer: {
            PrimaryButton(title: content.button ?? "Continue", action: onContinue)
                .accessibilityIdentifier(AccessibilityID.primaryAction)
        }
    }
}
