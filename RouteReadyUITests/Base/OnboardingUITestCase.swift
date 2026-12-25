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
    ///
    /// It must stay synchronous: with an `async` one, a failed assertion ends the whole test process, and a retry in the same process never happens.
    override nonisolated func tearDown() {
        MainActor.assumeIsolated {
            XCUIDevice.shared.orientation = .portrait
        }
        super.tearDown()
    }
}
