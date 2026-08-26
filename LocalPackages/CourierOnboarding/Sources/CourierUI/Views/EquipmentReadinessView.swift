import CourierDomain
import DesignSystem
import SwiftUI

public struct EquipmentReadinessView: View {
    private let viewModel: EquipmentReadinessViewModel

    public init(viewModel: EquipmentReadinessViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        OnboardingScaffold(
            title: "Check your equipment",
            subtitle: "Confirm the essentials for your \(viewModel.transportMode.title.lowercased()) setup."
        ) {
            VStack(spacing: Spacing.element) {
                ForEach(viewModel.requiredItems, id: \.self) { item in
                    Button {
                        viewModel.toggle(item)
                    } label: {
                        HStack(spacing: Spacing.element) {
                            Image(systemName: item.systemImage)
                                .frame(width: 24)
                            Text(item.title)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Image(systemName: viewModel.isConfirmed(item) ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(viewModel.isConfirmed(item) ? Color.accentColor : Color.secondary)
                        }
                        .font(.headline)
                        .padding()
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                }
            }
        } footer: {
            PrimaryButton(
                title: "Continue",
                isEnabled: viewModel.isComplete,
                action: viewModel.continueTapped
            )
        }
    }
}
