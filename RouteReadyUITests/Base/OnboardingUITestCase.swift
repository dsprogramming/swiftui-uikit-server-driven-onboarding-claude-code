import XCTest

/// Everything a scenario needs before it starts speaking the courier's vocabulary.
@MainActor
class OnboardingUITestCase: XCTestCase, OnboardingSteps {
    let app = XCUIApplication()

    /// `XCTestCase` declares this without actor isolation, so the override has to match it.
    nonisolated override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }
}
