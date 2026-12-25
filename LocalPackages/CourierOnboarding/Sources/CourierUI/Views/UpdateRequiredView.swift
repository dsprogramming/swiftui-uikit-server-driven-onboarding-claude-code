import DesignSystem
import SwiftUI

/// Shown instead of the flow when it has a required step this app does not know.
struct UpdateRequiredView: View {
    let onTryAgain: () -> Void

    var body: some View {
        OnboardingScaffold(
            screen: .updateRequired,
            title: "Update RouteReady",
            subtitle: "The setup has a new step that this version of the app cannot show. Install the latest version, then try again.",
            picture: ScreenPicture(scene: .parcel(with: []), inColumn: .illustration(.parcel, .aboveTitle)),
            isFirstInStack: true
        ) {
            EmptyView()
        } footer: {
            PrimaryButton(title: "Try again", action: onTryAgain)
                .accessibilityIdentifier(AccessibilityID.primaryAction)
        }
    }
}
