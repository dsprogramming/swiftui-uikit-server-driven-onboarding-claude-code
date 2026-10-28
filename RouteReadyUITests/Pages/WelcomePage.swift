import XCTest

final class WelcomePage: ScreenPage {
    init(app: XCUIApplication) {
        super.init(app: app, screen: .welcome)
    }

    func startPlanning() {
        tapContinue()
    }
}
