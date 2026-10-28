import XCTest

final class WeeklyHoursPage: ScreenPage {
    init(app: XCUIApplication) {
        super.init(app: app, screen: .weeklyHours)
    }

    /// The step holds a single field, so the automation does not need an identity to find it.
    func enterHours(_ value: String) {
        let field = app.textFields.firstMatch
        field.tap()
        field.typeText(value)
    }
}
