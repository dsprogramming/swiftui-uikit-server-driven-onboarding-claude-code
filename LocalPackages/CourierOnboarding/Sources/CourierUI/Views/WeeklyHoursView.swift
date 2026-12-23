import DesignSystem
import SwiftUI

public struct WeeklyHoursView: View {
    private let viewModel: WeeklyHoursViewModel

    @FocusState private var isFieldFocused: Bool

    public init(viewModel: WeeklyHoursViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        OnboardingScaffold(
            screen: .weeklyHours,
            title: "Set your weekly availability",
            subtitle: "Use the time you expect to be actively accepting and completing deliveries.",
            scene: .clock,
            artwork: isFieldFocused ? nil : ScreenArtwork(illustration: .availability, placement: .inFreeSpace),
            keepsContentEndVisible: isFieldFocused
        ) {
            FormField(
                title: "Hours per week",
                icon: .clock,
                placeholder: "For example, 20",
                text: Binding(
                    get: { viewModel.input },
                    set: { viewModel.inputChanged($0) }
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
}
