import XCTest

final class PlanPage: ScreenPage {
    init(app: XCUIApplication) {
        super.init(app: app, screen: .plan)
    }

    func finishSetup() {
        tapContinue()
    }

    func startOver() {
        secondaryAction.tap()
    }
}
