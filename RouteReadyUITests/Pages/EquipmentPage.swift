import XCTest

final class EquipmentPage: ScreenPage {
    init(app: XCUIApplication) {
        super.init(app: app, screen: .equipmentReadiness)
    }

    /// Driven by the configuration, so a test asks rather than assumes how many items this transport needs.
    var requiredItemCount: Int {
        optionCount
    }

    func confirmItem(_ index: Int) {
        reveal(option(index))
        option(index).tap()
    }

    func confirmEveryItem() {
        for index in 0..<requiredItemCount {
            confirmItem(index)
        }
    }

    func changeTransport() {
        secondaryAction.tap()
    }
}
