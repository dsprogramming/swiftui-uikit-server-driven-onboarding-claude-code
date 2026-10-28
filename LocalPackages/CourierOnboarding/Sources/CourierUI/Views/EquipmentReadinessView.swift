import CourierDomain
import DesignSystem
import SwiftUI

public struct EquipmentReadinessView: View {
    private let viewModel: EquipmentReadinessViewModel
    private let onChangeTransport: () -> Void

    public init(viewModel: EquipmentReadinessViewModel, onChangeTransport: @escaping () -> Void) {
        self.viewModel = viewModel
        self.onChangeTransport = onChangeTransport
    }

    public var body: some View {
        OnboardingScaffold(
            screen: .equipmentReadiness,
            title: "Check your equipment",
            subtitle: "Confirm the essentials for your \(viewModel.transportMode.title.lowercased()) setup."
        ) {
            VStack(spacing: Spacing.element) {
                ForEach(Array(viewModel.requiredItems.enumerated()), id: \.element) { index, item in
                    Button {
                        viewModel.toggle(item)
                    } label: {
                        HStack(spacing: Spacing.element) {
                            Image(systemName: item.systemImage)
                                .frame(width: 24)
                            Text(item.title)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            SelectionMark(isSelected: viewModel.isConfirmed(item))
                        }
                        .font(.headline)
                        .padding()
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier(AccessibilityID.option(index))
                }
            }
        } footer: {
            VStack(spacing: Spacing.element) {
                PrimaryButton(
                    title: "Continue",
                    isEnabled: viewModel.isComplete,
                    action: viewModel.continueTapped
                )
                .accessibilityIdentifier(AccessibilityID.primaryAction)
                SecondaryButton(title: "Change transport", action: onChangeTransport)
                    .accessibilityIdentifier(AccessibilityID.secondaryAction)
            }
        }
    }
}
