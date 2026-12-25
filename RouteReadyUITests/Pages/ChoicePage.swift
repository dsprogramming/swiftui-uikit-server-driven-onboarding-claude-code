import CourierUI
import XCTest

/// Serves every step that offers options, mirroring the single `ChoiceView` the application uses for them.
final class ChoicePage: ScreenPage {
    func select(_ index: Int) {
        revealOption(index)
        option(index).tap()
    }

    /// Driven by the flow, so a test asks rather than assumes how many options there are.
    func selectEveryOption() {
        for index in 0..<optionCount {
            select(index)
        }
    }

    /// The second button, which leads back to the choice this step depends on.
    func changeTheChoice() {
        secondaryAction.tap()
    }
}
