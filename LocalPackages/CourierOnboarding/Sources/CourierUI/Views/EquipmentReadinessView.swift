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
            subtitle: "Confirm the essentials for your \(viewModel.transportMode.title.lowercased()) setup.",
            picture: ScreenPicture(scene: .parcel(with: viewModel.requiredItems.map(\.icon)), inColumn: .sceneBehindTitle)
        ) {
            VStack(spacing: Spacing.betweenCards) {
                ForEach(Array(viewModel.requiredItems.enumerated()), id: \.element) { index, item in
                    SelectionCard(
                        title: item.title,
                        icon: item.icon,
                        isSelected: viewModel.isConfirmed(item)
                    ) {
                        viewModel.toggle(item)
                    }
                    .accessibilityIdentifier(AccessibilityID.option(index))
                }
            }
        } footer: {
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
