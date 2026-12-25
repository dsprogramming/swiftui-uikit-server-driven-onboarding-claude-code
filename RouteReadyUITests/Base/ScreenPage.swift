import CourierUI
import XCTest

/// One onboarding step as the automation sees it.
///
/// A page knows how to recognize itself and how to reach the controls every step shares.
/// Screen-specific vocabulary belongs in a subclass, and the courier's wording belongs in `OnboardingSteps`.
@MainActor
class ScreenPage {
    /// The margin `OnboardingScaffold` keeps on each side, restated because this target does not link `DesignSystem`.
    static let horizontalMargin: CGFloat = 24

    /// The widest the controls become beside a picture and under it, restated from `ScreenLayout`.
    static let widthBesidePicture: CGFloat = 440
    static let widthUnderPicture: CGFloat = 520

    /// The gap between two buttons on one line, which a short screen uses.
    static let betweenButtons: CGFloat = 12

    /// The strip at the side of a closed folding phone, where the system puts the camera, the clock, and Back.
    ///
    /// The app leaves it free through the safe area, which a reading of the screen does not contain.
    private static let systemStripWidth: CGFloat = 60

    /// Only the outer screen of a folding phone is this narrow and this close to a square.
    static func systemStrip(in window: CGRect) -> CGFloat {
        window.width < window.height && window.width < 600 && window.height < window.width * 1.5 ? systemStripWidth : 0
    }

    let app: XCUIApplication

    private let screen: AccessibilityID.Screen

    init(app: XCUIApplication, screen: AccessibilityID.Screen) {
        self.app = app
        self.screen = screen
    }

    var primaryAction: XCUIElement {
        app.buttons[AccessibilityID.primaryAction]
    }

    var secondaryAction: XCUIElement {
        app.buttons[AccessibilityID.secondaryAction]
    }

    /// What went wrong with the plan, when something did.
    var message: XCUIElement {
        app.staticTexts[AccessibilityID.message]
    }

    /// The whole number of stops at the start of the estimate, which the summary and the completion screen both show.
    ///
    /// The number is the product's result rather than copy, so it is what a scenario asserts; the noun after it is not.
    var estimatedStops: Int? {
        let label = app.staticTexts[AccessibilityID.estimate].label
        return label.split(separator: " ").first.flatMap { Int($0) }
    }

    /// The system Back control, which is the only navigation the application does not draw itself.
    ///
    /// It is found by the identifier UIKit gives it, because a folding phone takes it out of the navigation bar and puts it at the side.
    /// The bar is the way to it on a system that gives it no identifier.
    var backControl: XCUIElement {
        let identified = app.buttons["BackButton"].firstMatch
        return identified.exists ? identified : app.navigationBars.buttons.firstMatch
    }

    /// Whether the system offers a way back, which no screen after a committed plan should.
    var offersBack: Bool {
        backControl.exists
    }

    /// How many options the flow gave this step.
    var optionCount: Int {
        read().optionFrames.count
    }

    var canContinue: Bool {
        primaryAction.isEnabled
    }

    /// Whether a tap would reach the action at all, which is what a layout failure takes away.
    ///
    /// This is independent of `canContinue`: a disabled control is still reachable, while a control
    /// pushed off screen by large text is not.
    var isContinueReachable: Bool {
        primaryAction.isHittable
    }

    /// Whether the step can scroll content that does not fit.
    ///
    /// Reachability alone cannot detect a step that outgrew the screen, because a stack without a
    /// scroll view compresses its children instead of pushing them out of the window. Measured on a
    /// scaffold with its scroll view removed, every control stayed on screen and hittable while the
    /// rows lost a third of their height and began to overlap the footer.
    var hasScrollableContent: Bool {
        app.scrollViews.firstMatch.exists
    }

    /// Reads the whole screen in one request, which is the cheap way to learn more than one thing about it.
    func read(file: StaticString = #filePath, line: UInt = #line) -> ScreenReading {
        do {
            return try ScreenReading(of: app)
        } catch {
            XCTFail("The screen cannot be read: \(error)", file: file, line: line)
            return ScreenReading()
        }
    }

    /// Scrolls until the whole row is visible. Does nothing when it already is.
    ///
    /// A row stays in the hierarchy while it is off screen, so existence says nothing about whether a courier sees it.
    @discardableResult
    func revealOption(_ index: Int) -> Bool {
        reveal { $0.optionFrames[AccessibilityID.option(index)] }
    }

    /// The same for a text the audit reports, which has no identity in a reading.
    ///
    /// A text inside a row is revealed together with its row.
    func revealRowOrText(_ text: XCUIElement) -> Bool {
        reveal { screen in
            let frame = text.frame
            return optionFrame(containing: frame, in: screen) ?? frame
        }
    }

    private func reveal(_ frame: (ScreenReading) -> CGRect?) -> Bool {
        for _ in 0..<Self.mostDrags {
            let screen = read()
            guard let frame = frame(screen) else { return false }
            if screen.isWhollyVisible(frame) { return true }
            let area = screen.scrollingArea
            let isBelow = frame.maxY > area.maxY
            // Short of the whole area, so a finger never starts or ends on its edge.
            let longest = area.height * 0.6
            let missing = isBelow ? frame.maxY - area.maxY : area.minY - frame.minY
            // A drag moves the content a little less than the finger, which first has to pass the recognition distance.
            let distance = min(max(missing + Self.recognitionDistance, Self.shortestDrag), longest)
            drag(by: isBelow ? -distance : distance, in: area)
        }
        let screen = read()
        return frame(screen).map(screen.isWhollyVisible) ?? false
    }

    private static let mostDrags = 12
    private static let recognitionDistance: CGFloat = 12

    /// A tablet does not take a drag of 15 points for a scroll, so a row cut by a few points would never move.
    private static let shortestDrag: CGFloat = 44

    private func drag(by distance: CGFloat, in area: CGRect) {
        let window = app.coordinate(withNormalizedOffset: .zero)
        let start = window.withOffset(CGVector(dx: area.midX, dy: area.midY - distance / 2))
        let end = window.withOffset(CGVector(dx: area.midX, dy: area.midY + distance / 2))
        // Holding at the end stops the content there instead of letting it glide.
        start.press(forDuration: 0.05, thenDragTo: end, withVelocity: .slow, thenHoldForDuration: 0.2)
    }

    /// Waits for this step to be the one on screen, and reports against the caller rather than this file.
    @discardableResult
    func awaitAppearance(file: StaticString = #filePath, line: UInt = #line) -> Self {
        XCTAssertTrue(
            title.appears(within: .screen),
            "The screen \(screen.identifier) never appeared",
            file: file,
            line: line
        )
        return self
    }

    /// Waits until the action stops changing its look, because a button fades after a tap even with animations off.
    ///
    /// Whatever judges a picture of the screen would otherwise judge the middle of the fade.
    func awaitStillAction(file: StaticString = #filePath, line: UInt = #line) {
        let deadline = Date(timeIntervalSinceNow: .screen)
        var earlier = primaryAction.screenshot().pngRepresentation
        while Date() < deadline {
            RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.1))
            let current = primaryAction.screenshot().pngRepresentation
            if current == earlier { return }
            earlier = current
        }
        XCTFail("The action on the \(screen.identifier) screen never stopped changing", file: file, line: line)
    }

    func option(_ index: Int) -> XCUIElement {
        app.buttons[AccessibilityID.option(index)]
    }

    /// The row a label belongs to. The audit reports the label, which has no identity of its own.
    func optionFrame(containing frame: CGRect, in screen: ScreenReading) -> CGRect? {
        screen.optionFrames.values.first { $0.contains(CGPoint(x: frame.midX, y: frame.midY)) }
    }

    func tapContinue() {
        primaryAction.tap()
    }

    private var title: XCUIElement {
        app.staticTexts[screen.identifier]
    }
}

extension TimeInterval {
    /// Covers process start plus the asynchronous configuration load behind the loading screen.
    ///
    /// Both limits are for a slow CI machine, where the app can stall for many seconds; a wait ends as soon as the element is there, so they cost a fast machine nothing.
    static let launch: TimeInterval = 60

    /// Covers a push or pop between two steps.
    static let screen: TimeInterval = 20
}
