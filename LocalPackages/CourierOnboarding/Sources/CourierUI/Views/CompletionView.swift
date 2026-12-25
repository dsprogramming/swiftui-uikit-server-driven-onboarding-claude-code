import CourierDomain
import DesignSystem
import SwiftUI

/// The end of onboarding: the plan the courier just accepted, and the only way forward from it.
///
/// It replaces the whole navigation stack, so Back cannot reopen a step whose answers are already committed.
struct CompletionView: View {
    let content: CompletionContent
    let review: FlowReview
    let onPlanAgain: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        OnboardingScaffold(
            screen: .completion,
            title: content.title,
            subtitle: content.text,
            picture: ScreenPicture(content.picture),
            density: .compact,
            isFirstInStack: true
        ) {
            VStack(alignment: .leading, spacing: Spacing.betweenSections) {
                if review.total != nil || !tiles.isEmpty {
                    InfoCard(sidePadding: Spacing.noteInset) {
                        VStack(spacing: Spacing.cardRowsVertical) {
                            if let total = review.total { estimate(total) }
                            choices
                        }
                        .padding(.vertical, Spacing.cardRowsVertical)
                    }
                }
                NoteText("This is a demo: the plan was not sent anywhere or stored. A new plan starts with empty answers.")
            }
        } footer: {
            PrimaryButton(title: content.button ?? "Plan again", action: onPlanAgain)
                .accessibilityIdentifier(AccessibilityID.primaryAction)
        }
    }

    private func estimate(_ total: FlowReview.Total) -> some View {
        VStack(spacing: 0) {
            Text(total.caption)
                .textStyle(.cardCaption)
                .foregroundStyle(ColorToken.textSecondary)
            Text(total.value)
                .textStyle(.bigNumber)
                .foregroundStyle(ColorToken.textPrimary)
                .accessibilityIdentifier(AccessibilityID.estimate)
        }
    }

    /// A tile has no label, so it shows only the answers that make sense without one.
    private var tiles: [FlowReview.Row] { review.rows.filter(\.standsAlone) }

    /// Three tiles in a row, or one under another when the text is too large for a third of the card.
    private var choices: some View {
        let tilesInRow = dynamicTypeSize.isAccessibilitySize ? 1 : 3
        return VStack(spacing: Spacing.betweenSections) {
            ForEach(Array(stride(from: 0, to: tiles.count, by: tilesInRow)), id: \.self) { start in
                HStack(alignment: .top, spacing: 0) {
                    ForEach(tiles[start..<min(start + tilesInRow, tiles.count)]) { tile in
                        IconTile(title: tile.value, icon: tile.icon)
                    }
                }
            }
        }
    }
}
