import XCTest

/// The screen that follows the flow once the plan is accepted.
final class CompletionPage: ScreenPage {
    init(app: XCUIApplication) {
        super.init(app: app, screen: .completion)
    }

    func planAnotherWeek() {
        tapContinue()
    }
}
