import CourierDomain
import DesignSystem
import SwiftUI

/// The end of onboarding: the plan the courier just accepted, and the only way forward from it.
///
/// It replaces the whole navigation stack, so Back cannot reopen a step whose answers are already committed.
public struct SetupCompleteView: View {
    private let input: CapacityInput
    private let estimate: DeliveryCapacity
    private let onPlanAgain: () -> Void

    public init(input: CapacityInput, estimate: DeliveryCapacity, onPlanAgain: @escaping () -> Void) {
        self.input = input
        self.estimate = estimate
        self.onPlanAgain = onPlanAgain
    }

    public var body: some View {
        OnboardingScaffold(
            screen: .setupComplete,
            title: "You're ready to deliver",
            subtitle: "Your setup is complete. Use this plan as a starting point for the week ahead."
        ) {
            VStack(alignment: .leading, spacing: Spacing.section) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(.tint)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Spacing.tight) {
                    Text("Your weekly target")
                        .font(.subheadline)
                        .foregroundStyle(AccessibleColor.secondaryText)
                    Text(estimate.estimatedStops.counted(singular: "stop", plural: "stops"))
                        .font(.system(.largeTitle, design: .rounded, weight: .bold))
                        .accessibilityIdentifier(AccessibilityID.capacityEstimate)
                    Text("\(input.transportMode.title) · \(input.serviceArea.title) · \(input.weeklyHours.value.plainText) hours / week")
                        .font(.headline)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text("Nothing is stored on this device. Planning another week starts again with empty answers.")
                    .font(.footnote)
                    .foregroundStyle(AccessibleColor.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } footer: {
            PrimaryButton(title: "Plan another week", action: onPlanAgain)
                .accessibilityIdentifier(AccessibilityID.primaryAction)
        }
    }
}
