import XCTest

/// Everything a scenario needs before it starts speaking the courier's vocabulary.
@MainActor
class OnboardingUITestCase: XCTestCase, OnboardingSteps {
    let app = XCUIApplication()

    /// `XCTestCase` declares this without actor isolation, so the override has to match it.
    override nonisolated func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    /// The simulator keeps the orientation between runs, so a scenario that turned the device hands it back upright.
    override func tearDown() async throws {
        XCUIDevice.shared.orientation = .portrait
        try await super.tearDown()
    }
}
