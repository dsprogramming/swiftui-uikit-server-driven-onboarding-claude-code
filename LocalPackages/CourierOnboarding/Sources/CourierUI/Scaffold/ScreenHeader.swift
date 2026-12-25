import DesignSystem
import SwiftUI

/// The title and the description of a step.
struct ScreenHeader: View {
    let screen: AccessibilityID.Screen
    let title: String
    let subtitle: String?
    let plan: ScreenPlan

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.titleToDescription) {
            Text(title)
                .textStyle(plan.titleStyle)
                .foregroundStyle(ColorToken.textPrimary)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier(screen.identifier)
                .padding(.trailing, plan.titleTrailing)
                .anchorPreference(key: TitleBounds.self, value: .bounds) { $0 }
                // The road under the title takes its height from the space above, so the scene never moves the content.
                .offset(y: plan.picture == .behindTitle ? -SceneMetrics.belowTitle : .zero)
            if let subtitle {
                Text(subtitle)
                    .textStyle(plan.layout.descriptionStyle)
                    .foregroundStyle(ColorToken.textSecondary)
            }
        }
    }
}

/// Where the title is, for a scene that ends under its last line.
struct TitleBounds: PreferenceKey {
    static var defaultValue: Anchor<CGRect>? { nil }

    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) {
        value = value ?? nextValue()
    }
}
