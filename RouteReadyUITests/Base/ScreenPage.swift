import CourierUI
import XCTest

/// One onboarding step as the automation sees it.
///
/// A page knows how to recognize itself and how to reach the controls every step shares.
/// Screen-specific vocabulary belongs in a subclass, and the courier's wording belongs in `OnboardingSteps`.
@MainActor
class ScreenPage {
    /// The margin `OnboardingScaffold` keeps on each side, restated because this target does not link `DesignSystem`.
    static let horizontalMargin: CGFloat = 20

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
