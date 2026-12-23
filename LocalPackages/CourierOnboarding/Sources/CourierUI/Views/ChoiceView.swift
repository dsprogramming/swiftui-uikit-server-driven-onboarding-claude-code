import DesignSystem
import SwiftUI

struct ChoiceView<Option: Hashable & Sendable>: View {
    let screen: AccessibilityID.Screen
    let title: String
    let subtitle: String
    let scene: SceneSubject
    var artwork: ScreenArtwork?
    let viewModel: ChoiceViewModel<Option>
    let label: (Option) -> String
    let icon: (Option) -> Icon

    var body: some View {
        OnboardingScaffold(
            screen: screen,
            title: title,
            subtitle: subtitle,
            scene: scene,
            artwork: artwork,
            hasSceneBehindTitle: artwork == nil
        ) {
            VStack(spacing: Spacing.betweenCards) {
                ForEach(Array(viewModel.options.enumerated()), id: \.element) { index, option in
                    SelectionCard(
                        title: label(option),
                        icon: icon(option),
                        isSelected: viewModel.selected == option
                    ) {
                        viewModel.select(option)
                    }
                    .accessibilityIdentifier(AccessibilityID.option(index))
                }
            }
        } footer: {
            PrimaryButton(
                title: "Continue",
                isEnabled: viewModel.selected != nil,
                action: viewModel.continueTapped
            )
            .accessibilityIdentifier(AccessibilityID.primaryAction)
        }
    }
}
