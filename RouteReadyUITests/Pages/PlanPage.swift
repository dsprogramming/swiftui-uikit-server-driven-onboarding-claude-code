import XCTest

final class PlanPage: ScreenPage {
    init(app: XCUIApplication) {
        super.init(app: app, screen: .capacitySummary)
    }

    func finishSetup() {
        tapContinue()
    }

    func startOver() {
        secondaryAction.tap()
    }
}
