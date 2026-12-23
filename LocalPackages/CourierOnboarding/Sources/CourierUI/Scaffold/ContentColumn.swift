import DesignSystem
import SwiftUI

/// Limits the width of the text and the controls and keeps their margins.
struct ContentColumn: ViewModifier {
    let plan: ScreenPlan

    func body(content: Content) -> some View {
        content
            .frame(maxWidth: plan.layout.contentWidth)
            .padding(plan.layout.contentMargins(insets: plan.geometry.insets))
            .frame(maxWidth: .infinity)
    }
}
