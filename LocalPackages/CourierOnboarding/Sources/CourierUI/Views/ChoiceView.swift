import DesignSystem
import SwiftUI

struct ChoiceView<Option: Hashable & Sendable>: View {
    private let screen: AccessibilityID.Screen
    private let title: String
    private let subtitle: String
    private let label: (Option) -> String
    private let viewModel: ChoiceViewModel<Option>

    init(
        screen: AccessibilityID.Screen,
        title: String,
        subtitle: String,
        viewModel: ChoiceViewModel<Option>,
        label: @escaping (Option) -> String
    ) {
        self.screen = screen
        self.title = title
        self.subtitle = subtitle
        self.viewModel = viewModel
        self.label = label
    }

    var body: some View {
        OnboardingScaffold(screen: screen, title: title, subtitle: subtitle) {
            VStack(spacing: Spacing.element) {
                ForEach(Array(viewModel.options.enumerated()), id: \.element) { index, option in
                    Button {
                        viewModel.select(option)
                    } label: {
                        HStack {
                            Text(label(option))
                            Spacer()
                            SelectionMark(isSelected: viewModel.selected == option)
                        }
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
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
