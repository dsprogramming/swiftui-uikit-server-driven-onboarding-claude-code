import CourierUI
import XCTest

final class PlanPage: ScreenPage {
    init(app: XCUIApplication) {
        super.init(app: app, screen: .capacitySummary)
    }

    var estimate: String {
        app.staticTexts[AccessibilityID.capacityEstimate].label
    }

    func startOver() {
        secondaryAction.tap()
    }
}
