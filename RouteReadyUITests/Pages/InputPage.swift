import XCTest

/// Serves every step that asks for a number.
final class InputPage: ScreenPage {
    /// The step holds a single field, so the automation does not need an identity to find it.
    private var field: XCUIElement {
        app.textFields.firstMatch
    }

    var enteredText: String? {
        field.value as? String
    }

    /// Types after whatever the field already holds.
    func enter(_ value: String) {
        field.tap()
        field.typeText(value)
        awaitKeyboard()
    }

    /// A tablet docks the keyboard a moment after the first key, which moves the action the scenario taps next.
    private func awaitKeyboard() {
        _ = app.keyboards.firstMatch.appears(within: 5)
    }

    /// Clears the field first, so the value under test is the only one in it.
    ///
    /// An empty field reports its placeholder as its value; deleting that many characters from nothing is harmless.
    /// The tap is at the end of the field, because one in the middle can leave the cursor in front of the text, where there is nothing to delete.
    func replace(with value: String) {
        field.coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.5)).tap()
        let current = field.value as? String ?? ""
        field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: current.count))
        field.typeText(value)
        awaitKeyboard()
    }
}
