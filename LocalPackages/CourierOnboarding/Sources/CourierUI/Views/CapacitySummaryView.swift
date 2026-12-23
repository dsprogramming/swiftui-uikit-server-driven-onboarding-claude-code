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
            subtitle: "A simple operating estimate based on the choices in this setup.",
            picture: ScreenPicture(scene: .parcel(with: [])),
            density: .tight
        ) {
            VStack(alignment: .leading, spacing: Spacing.betweenSections) {
                HighlightCard(caption: "Estimated weekly capacity", illustration: .parcel) {
                    Text(estimate.estimatedStops.counted(singular: "stop", plural: "stops"))
                        .accessibilityIdentifier(AccessibilityID.capacityEstimate)
                }
                InfoCard {
                    VStack(spacing: 0) {
                        SummaryRow(label: "Transport", value: input.transportMode.title, icon: input.transportMode.icon)
                        SummaryRow(label: "Equipment", value: equipmentSummary, icon: .bag)
                        SummaryRow(label: "Area", value: input.serviceArea.title, icon: input.serviceArea.icon)
                        SummaryRow(label: "Availability", value: input.weeklyHours.summary, icon: .clock, showsDivider: false)
                    }
                }
                NoteText(guaranteeNote)
            }
        } footer: {
            PrimaryButton(title: "Finish setup", action: onFinish)
                .accessibilityIdentifier(AccessibilityID.primaryAction)
            SecondaryButton(title: "Start over", action: onStartOver)
                .accessibilityIdentifier(AccessibilityID.secondaryAction)
        }
    }

    private let guaranteeNote = """
        This planning estimate is not a guarantee. \
        Actual capacity varies with demand, distance, traffic, and pickup times.
        """

    private var equipmentSummary: String {
        "\(equipmentReadiness.confirmedItems.count.counted(singular: "item", plural: "items")) ready"
    }
}
