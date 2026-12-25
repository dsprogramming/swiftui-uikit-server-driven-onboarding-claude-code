import CourierDomain
import DesignSystem
import SwiftUI

/// The last step: every answer, the estimate, and the way to accept them.
struct SummaryView: View {
    let step: FlowStep
    let note: String?
    let review: FlowReview
    let status: StepStatus
    let isFirst: Bool
    let onSend: () -> Void
    let onStartOver: () -> Void

    var body: some View {
        OnboardingScaffold(
            screen: .step(step.id.rawValue),
            title: step.title,
            subtitle: step.text,
            // The highlighted card has a picture of its own, so one column shows no other.
            picture: ScreenPicture(scene: ScreenPicture(step.picture).scene),
            density: .tight,
            isFirstInStack: isFirst
        ) {
            VStack(alignment: .leading, spacing: Spacing.betweenSections) {
                StatusMessage(status: status)
                if let total = review.total {
                    HighlightCard(caption: total.caption, illustration: .parcel) {
                        Text(total.value)
                            .accessibilityIdentifier(AccessibilityID.estimate)
                    }
                }
                if !review.rows.isEmpty {
                    InfoCard {
                        VStack(spacing: 0) {
                            ForEach(review.rows) { row in
                                SummaryRow(
                                    label: row.label,
                                    value: row.value,
                                    icon: row.icon,
                                    showsDivider: row.id != review.rows.last?.id
                                )
                            }
                        }
                    }
                }
                if let note { NoteText(note) }
            }
        } footer: {
            PrimaryButton(title: sendTitle, isInProgress: status.value == .sending, action: onSend)
                .accessibilityIdentifier(AccessibilityID.primaryAction)
            SecondaryButton(title: "Start over", action: onStartOver)
                .accessibilityIdentifier(AccessibilityID.secondaryAction)
        }
    }

    private var sendTitle: String {
        switch status.value {
        case .sending: "Sending…"
        case .notSent: "Try again"
        case .normal, .rejected, .flowChanged: "Send plan"
        }
    }
}
