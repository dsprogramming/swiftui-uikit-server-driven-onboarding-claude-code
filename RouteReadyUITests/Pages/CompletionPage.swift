import XCTest

/// The screen that follows the flow once the courier accepts the plan.
final class CompletionPage: ScreenPage {
    init(app: XCUIApplication) {
        super.init(app: app, screen: .completion)
    }

    func planAnotherWeek() {
        tapContinue()
    }
}
