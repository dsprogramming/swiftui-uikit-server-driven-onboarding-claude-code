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

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    public init(input: CapacityInput, estimate: DeliveryCapacity, onPlanAgain: @escaping () -> Void) {
        self.input = input
        self.estimate = estimate
        self.onPlanAgain = onPlanAgain
    }

    public var body: some View {
        OnboardingScaffold(
            screen: .setupComplete,
            title: "You're ready to deliver",
            subtitle: "Your setup is complete. Use this plan as a starting point for the week ahead.",
            picture: ScreenPicture(scene: .ready, inColumn: .illustration(.ready, .aboveTitle)),
            density: .compact,
            isFirstInStack: true
        ) {
            VStack(alignment: .leading, spacing: Spacing.betweenSections) {
                InfoCard(sidePadding: Spacing.noteInset) {
                    VStack(spacing: Spacing.cardRowsVertical) {
                        VStack(spacing: 0) {
                            Text("Your weekly target")
                                .textStyle(.cardCaption)
                                .foregroundStyle(ColorToken.textSecondary)
                            Text(estimate.estimatedStops.counted(singular: "stop", plural: "stops"))
                                .textStyle(.bigNumber)
                                .foregroundStyle(ColorToken.textPrimary)
                                .accessibilityIdentifier(AccessibilityID.capacityEstimate)
                        }
                        choices
                    }
                    .padding(.vertical, Spacing.cardRowsVertical)
                }
                NoteText("Nothing is stored on this device. Planning another week starts again with empty answers.")
            }
        } footer: {
            PrimaryButton(title: "Plan another week", action: onPlanAgain)
                .accessibilityIdentifier(AccessibilityID.primaryAction)
        }
    }

    /// Three tiles side by side, or one under another when the text is too large for a third of the card.
    private var choices: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: Spacing.betweenSections))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 0))
        return layout {
            IconTile(title: input.transportMode.title, icon: input.transportMode.icon)
            IconTile(title: input.serviceArea.title, icon: input.serviceArea.icon)
            IconTile(title: input.weeklyHours.summary, icon: .clock)
        }
    }
}
