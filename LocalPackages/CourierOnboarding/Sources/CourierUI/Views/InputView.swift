import CourierDomain
import DesignSystem
import SwiftUI

/// A question answered by typing a number.
struct InputView: View {
    let step: FlowStep
    let viewModel: InputViewModel
    let isFirst: Bool

    @FocusState private var isFieldFocused: Bool

    var body: some View {
        OnboardingScaffold(
            screen: .step(step.id.rawValue),
            title: step.title,
            subtitle: step.text,
            picture: isFieldFocused ? picture.withoutIllustration : picture,
            isFirstInStack: isFirst,
            keepsContentEndVisible: isFieldFocused
        ) {
            FormField(
                title: viewModel.content.field,
                icon: Icon(viewModel.content.icon),
                placeholder: viewModel.content.placeholder ?? "",
                text: Binding(
                    get: { viewModel.text },
                    set: { viewModel.textChanged($0) }
                ),
                keyboard: .decimal,
                errorText: viewModel.error?.message,
                isFocused: $isFieldFocused
            )
        } footer: {
            PrimaryButton(title: "Continue", action: viewModel.continueTapped)
                .accessibilityIdentifier(AccessibilityID.primaryAction)
        }
    }

    private var picture: ScreenPicture { ScreenPicture(step.picture) }
}
