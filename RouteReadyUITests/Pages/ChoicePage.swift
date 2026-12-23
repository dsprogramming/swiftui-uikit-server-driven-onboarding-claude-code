import CourierUI
import XCTest

/// Serves both selection steps, mirroring the single `ChoiceView` the application uses for each of them.
///
/// The step it represents arrives at creation, exactly as the concrete screen views supply it in the app.
final class ChoicePage: ScreenPage {
    func select(_ index: Int) {
        reveal(option(index))
        option(index).tap()
    }
}
