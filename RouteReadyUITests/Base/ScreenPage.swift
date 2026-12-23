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

    /// The whole number of stops at the start of the estimate, which the summary and the completion screen both show.
    ///
    /// The number is the product's result rather than copy, so it is what a scenario asserts; the noun after it is not.
    var estimatedStops: Int? {
        let label = app.staticTexts[AccessibilityID.capacityEstimate].label
        return label.split(separator: " ").first.flatMap { Int($0) }
    }

    /// Whether the navigation bar offers a way back, which no screen after a committed plan should.
    var offersBack: Bool {
        app.navigationBars.buttons.firstMatch.exists
    }

    /// How many rows the configuration produced for this step.
    var optionCount: Int {
        app.buttons
            .matching(NSPredicate(format: "identifier BEGINSWITH %@", AccessibilityID.optionPrefix))
            .count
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

    /// The actions this step offers, from top to bottom.
    var actionFrames: [CGRect] {
        [primaryAction, secondaryAction].filter(\.exists).map(\.frame)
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

    /// Whether the whole element is inside the part of the screen that scrolls, and not cut by its edge.
    ///
    /// Elements outside the scrolling content, such as a pinned button, are never cut.
    func isWhollyVisible(_ element: XCUIElement) -> Bool {
        let frame = element.frame
        guard !actionFrames.contains(frame) else { return true }
        // Half a point absorbs rounding.
        return frame.minY >= scrollingArea.minY - 0.5 && frame.maxY <= scrollingArea.maxY + 0.5
    }

    /// Scrolls until the whole element is visible. Does nothing when it already is.
    ///
    /// A row stays in the hierarchy while it is off screen, so existence says nothing about whether a courier sees it.
    @discardableResult
    func reveal(_ element: XCUIElement) -> Bool {
        for _ in 0..<Self.mostDrags where !isWhollyVisible(element) {
            let area = scrollingArea
            let frame = element.frame
            let isBelow = frame.maxY > area.maxY
            // Short of the whole area, so a finger never starts or ends on its edge.
            let longest = area.height * 0.6
            let missing = isBelow ? frame.maxY - area.maxY : area.minY - frame.minY
            // A drag moves the content a little less than the finger, which first has to pass the recognition distance.
            let distance = min(missing + Self.recognitionDistance, longest)
            drag(by: isBelow ? -distance : distance, in: area)
        }
        return isWhollyVisible(element)
    }

    private static let mostDrags = 12
    private static let recognitionDistance: CGFloat = 12

    /// The scroll view without the part under the navigation bar.
    private var scrollingArea: CGRect {
        let area = app.scrollViews.firstMatch.frame
        let bar = app.navigationBars.firstMatch
        guard bar.exists, bar.frame.maxY > area.minY else { return area }
        return CGRect(x: area.minX, y: bar.frame.maxY, width: area.width, height: area.maxY - bar.frame.maxY)
    }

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
            title.waitForExistence(timeout: .screen),
            "The \(screen.rawValue) step never appeared",
            file: file,
            line: line
        )
        return self
    }

    func option(_ index: Int) -> XCUIElement {
        app.buttons[AccessibilityID.option(index)]
    }

    /// The row a label belongs to. The audit reports the label, which has no identity of its own.
    func option(containing element: XCUIElement) -> XCUIElement? {
        let frame = element.frame
        return (0..<optionCount).map(option).first { $0.frame.contains(CGPoint(x: frame.midX, y: frame.midY)) }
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
    static let launch: TimeInterval = 20

    /// Covers a push or pop animation between two steps.
    static let screen: TimeInterval = 5
}
