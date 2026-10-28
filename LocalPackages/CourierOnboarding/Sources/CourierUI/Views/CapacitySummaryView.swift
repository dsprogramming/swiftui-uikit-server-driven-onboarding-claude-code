import CourierDomain
import DesignSystem
import SwiftUI

public struct CapacitySummaryView: View {
    private let input: CapacityInput
    private let equipmentReadiness: EquipmentReadiness
    private let estimate: DeliveryCapacity
    private let onFinish: () -> Void
    private let onStartOver: () -> Void

    public init(
        input: CapacityInput,
        equipmentReadiness: EquipmentReadiness,
        estimate: DeliveryCapacity,
        onFinish: @escaping () -> Void,
        onStartOver: @escaping () -> Void
    ) {
        self.input = input
        self.equipmentReadiness = equipmentReadiness
        self.estimate = estimate
        self.onFinish = onFinish
        self.onStartOver = onStartOver
    }

    public var body: some View {
        OnboardingScaffold(
            screen: .capacitySummary,
            title: "Your delivery plan",
            subtitle: "A simple operating estimate based on the choices in this setup."
        ) {
            VStack(alignment: .leading, spacing: Spacing.section) {
                VStack(alignment: .leading, spacing: Spacing.tight) {
                    Text("Estimated weekly capacity")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(estimate.estimatedStops.counted(singular: "stop", plural: "stops"))
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .accessibilityIdentifier(AccessibilityID.capacityEstimate)
                }
                Divider()
                summaryRow("Transport", input.transportMode.title)
                summaryRow("Equipment", "\(equipmentReadiness.confirmedItems.count.counted(singular: "item", plural: "items")) ready")
                summaryRow("Area", input.serviceArea.title)
                summaryRow("Availability", "\(input.weeklyHours.value.plainText) hours / week")
                Text("This planning estimate is not a guarantee. Actual capacity varies with demand, distance, traffic, and pickup times.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } footer: {
            VStack(spacing: Spacing.element) {
                PrimaryButton(title: "Finish setup", action: onFinish)
                    .accessibilityIdentifier(AccessibilityID.primaryAction)
                SecondaryButton(title: "Start over", action: onStartOver)
                    .accessibilityIdentifier(AccessibilityID.secondaryAction)
            }
        }
    }

    private func summaryRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).foregroundStyle(.secondary)
            Spacer()
            Text(value).fontWeight(.semibold)
        }
    }
}
