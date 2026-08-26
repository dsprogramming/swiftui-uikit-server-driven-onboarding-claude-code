import DesignSystem
import SwiftUI

struct ChoiceView<Option: Hashable & Sendable>: View {
    private let title: String
    private let subtitle: String
    private let label: (Option) -> String
    private let viewModel: ChoiceViewModel<Option>

    init(
        title: String,
        subtitle: String,
        viewModel: ChoiceViewModel<Option>,
        label: @escaping (Option) -> String
    ) {
        self.title = title
        self.subtitle = subtitle
        self.viewModel = viewModel
        self.label = label
    }

    var body: some View {
        OnboardingScaffold(title: title, subtitle: subtitle) {
            VStack(spacing: Spacing.element) {
                ForEach(viewModel.options, id: \.self) { option in
                    Button {
                        viewModel.select(option)
                    } label: {
                        HStack {
                            Text(label(option))
                            Spacer()
                            Image(systemName: viewModel.selected == option ? "checkmark.circle.fill" : "circle")
                        }
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                }
            }
        } footer: {
            PrimaryButton(
                title: "Continue",
                isEnabled: viewModel.selected != nil,
                action: viewModel.continueTapped
            )
        }
    }
}
