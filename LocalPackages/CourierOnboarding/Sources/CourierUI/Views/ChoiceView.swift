import CourierDomain
import DesignSystem
import SwiftUI

/// A question with a list of options, of which one or several can be selected.
struct ChoiceView: View {
    /// A second button, which leads back to the choice this question depends on.
    struct ChangeAction {
        let title: String
        let perform: () -> Void
    }

    let step: FlowStep
    let viewModel: ChoiceViewModel
    let status: StepStatus
    let isFirst: Bool
    var change: ChangeAction?

    var body: some View {
        OnboardingScaffold(
            screen: .step(step.id.rawValue),
            title: step.title,
            subtitle: step.text,
            picture: ScreenPicture(step.picture, selected: selectedIcons),
            isFirstInStack: isFirst
        ) {
            VStack(alignment: .leading, spacing: Spacing.betweenCards) {
                StatusMessage(status: status)
                ForEach(Array(viewModel.options.enumerated()), id: \.element.id) { index, option in
                    SelectionCard(
                        title: option.title,
                        icon: Icon(option.icon),
                        isSelected: viewModel.isSelected(option)
                    ) {
                        viewModel.tap(option)
                        status.answerChanged()
                    }
                    .accessibilityIdentifier(AccessibilityID.option(index))
                }
            }
        } footer: {
            PrimaryButton(
                title: "Continue",
                isEnabled: viewModel.canContinue,
                action: viewModel.continueTapped
            )
            .accessibilityIdentifier(AccessibilityID.primaryAction)
            if let change {
                SecondaryButton(title: change.title, action: change.perform)
                    .accessibilityIdentifier(AccessibilityID.secondaryAction)
            }
        }
    }

    private var selectedIcons: [Icon] {
        viewModel.options.filter(viewModel.isSelected).map { Icon($0.icon) }
    }
}
