import XCTest

/// The screen that follows the flow once the courier accepts the plan.
final class SetupCompletePage: ScreenPage {
    init(app: XCUIApplication) {
        super.init(app: app, screen: .setupComplete)
    }

    func planAnotherWeek() {
        tapContinue()
    }
}
