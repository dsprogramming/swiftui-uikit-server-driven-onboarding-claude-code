import XCTest

extension XCUIElement {
    /// Whether the element is there, looking at once and then twenty times a second until the time is up.
    ///
    /// `waitForExistence` looks for the first time after a whole second, even when the element is already on the screen, and that second was most of the time a scenario took.
    func appears(within timeout: TimeInterval) -> Bool {
        let deadline = Date(timeIntervalSinceNow: timeout)
        while !exists {
            guard Date() < deadline else { return false }
            RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.05))
        }
        return true
    }
}
