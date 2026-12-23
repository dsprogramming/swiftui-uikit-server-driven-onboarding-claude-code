import XCTest

final class WeeklyHoursPage: ScreenPage {
    init(app: XCUIApplication) {
        super.init(app: app, screen: .weeklyHours)
    }

    /// The step holds a single field, so the automation does not need an identity to find it.
    private var field: XCUIElement {
        app.textFields.firstMatch
    }

    var enteredHours: String? {
        field.value as? String
    }

    /// Types after whatever the field already holds.
    func enterHours(_ value: String) {
        field.tap()
        field.typeText(value)
        awaitKeyboard()
    }

    /// A tablet docks the keyboard a moment after the first key, which moves the action the scenario taps next.
    private func awaitKeyboard() {
        _ = app.keyboards.firstMatch.waitForExistence(timeout: 5)
    }

    /// Clears the field first, so the value under test is the only one in it.
    ///
    /// An empty field reports its placeholder as its value; deleting that many characters from nothing is harmless.
    func replaceHours(with value: String) {
        field.tap()
        let current = field.value as? String ?? ""
        field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: current.count))
        field.typeText(value)
        awaitKeyboard()
    }
}
