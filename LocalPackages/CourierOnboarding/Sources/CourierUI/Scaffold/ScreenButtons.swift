import DesignSystem
import SwiftUI

/// The buttons of a step: side by side where the window is short, one under another everywhere else.
struct ScreenButtons<Footer: View>: View {
    private let plan: ScreenPlan
    private let footer: Footer

    init(plan: ScreenPlan, @ViewBuilder footer: () -> Footer) {
        self.plan = plan
        self.footer = footer()
    }

    var body: some View {
        let row = plan.layout.putsButtonsSideBySide
            ? AnyLayout(HStackLayout(spacing: Spacing.betweenButtons))
            : AnyLayout(VStackLayout(spacing: Spacing.betweenButtons))
        row { footer }
            .modifier(ContentColumn(plan: plan))
    }
}
