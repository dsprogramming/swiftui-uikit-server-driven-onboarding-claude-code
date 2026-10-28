import CourierUI
import XCTest

/// The vocabulary a scenario is written in.
///
/// A test says what the courier does and what they should see.
/// A page says how that is reached on screen, and nothing above this layer touches an `XCUIElement`.
///
/// Every step forwards `file` and `line` so a failure is reported against the scenario that asked for it,
/// rather than against the shared helper that detected it.
@MainActor
protocol OnboardingSteps {
    var app: XCUIApplication { get }
}

// MARK: - Pages

extension OnboardingSteps {
    var welcome: WelcomePage { WelcomePage(app: app) }

    var transport: ChoicePage { ChoicePage(app: app, screen: .transportMode) }

    var equipment: EquipmentPage { EquipmentPage(app: app) }

    var serviceArea: ChoicePage { ChoicePage(app: app, screen: .serviceArea) }

    var weeklyHours: WeeklyHoursPage { WeeklyHoursPage(app: app) }

    var plan: PlanPage { PlanPage(app: app) }
}

// MARK: - What the courier does

extension OnboardingSteps {
    func launchTheApp(file: StaticString = #filePath, line: UInt = #line) {
        app.launch()
        XCTAssertTrue(
            app.staticTexts[AccessibilityID.Screen.welcome.identifier].waitForExistence(timeout: .launch),
            "The welcome step never appeared",
            file: file,
            line: line
        )
    }

    /// Launches with the text size forced to an accessibility category, the way a courier who needs
    /// larger type would see every step.
    func launchTheAppAtAccessibilityTextSize(file: StaticString = #filePath, line: UInt = #line) {
        app.launchArguments += [
            "-UIPreferredContentSizeCategoryName",
            "UICTContentSizeCategoryAccessibilityXL"
        ]
        launchTheApp(file: file, line: line)
    }

    func startPlanning(file: StaticString = #filePath, line: UInt = #line) {
        welcome.awaitAppearance(file: file, line: line).startPlanning()
    }

    func chooseTransport(at index: Int, file: StaticString = #filePath, line: UInt = #line) {
        let page = transport.awaitAppearance(file: file, line: line)
        page.select(index)
        page.tapContinue()
    }

    func chooseServiceArea(at index: Int, file: StaticString = #filePath, line: UInt = #line) {
        let page = serviceArea.awaitAppearance(file: file, line: line)
        page.select(index)
        page.tapContinue()
    }

    func confirmEveryEquipmentItem(file: StaticString = #filePath, line: UInt = #line) {
        let page = equipment.awaitAppearance(file: file, line: line)
        page.confirmEveryItem()
        page.tapContinue()
    }

    func changeTransport(file: StaticString = #filePath, line: UInt = #line) {
        equipment.awaitAppearance(file: file, line: line).changeTransport()
    }

    func enterWeeklyHours(_ value: String, file: StaticString = #filePath, line: UInt = #line) {
        let page = weeklyHours.awaitAppearance(file: file, line: line)
        page.enterHours(value)
        page.tapContinue()
    }

    func startOver(file: StaticString = #filePath, line: UInt = #line) {
        plan.awaitAppearance(file: file, line: line).startOver()
    }

    /// The system Back control, which is the only navigation the application does not draw itself.
    func goBack() {
        app.navigationBars.buttons.firstMatch.tap()
    }
}

// MARK: - What the courier should see

extension OnboardingSteps {
    func expectStep(
        _ screen: AccessibilityID.Screen,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        ScreenPage(app: app, screen: screen).awaitAppearance(file: file, line: line)
    }

    func expectContinueAvailable(
        on screen: AccessibilityID.Screen,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertTrue(
            ScreenPage(app: app, screen: screen).awaitAppearance(file: file, line: line).canContinue,
            "Continue should be available on the \(screen.rawValue) step",
            file: file,
            line: line
        )
    }

    func expectContinueUnavailable(
        on screen: AccessibilityID.Screen,
        because reason: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertFalse(
            ScreenPage(app: app, screen: screen).awaitAppearance(file: file, line: line).canContinue,
            reason,
            file: file,
            line: line
        )
    }

    /// Both halves of surviving large text: the action is still reachable, and content that outgrew
    /// the screen can be scrolled to rather than squeezed into it.
    func expectStepSurvivesLargeText(
        _ screen: AccessibilityID.Screen,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let page = ScreenPage(app: app, screen: screen).awaitAppearance(file: file, line: line)
        XCTAssertTrue(
            page.isContinueReachable,
            "Continue must stay reachable on the \(screen.rawValue) step",
            file: file,
            line: line
        )
        XCTAssertTrue(
            page.hasScrollableContent,
            "The \(screen.rawValue) step must scroll its content rather than compress it",
            file: file,
            line: line
        )
    }

    func expectADeliveryEstimate(file: StaticString = #filePath, line: UInt = #line) {
        let page = plan.awaitAppearance(file: file, line: line)
        XCTAssertFalse(page.estimate.isEmpty, "The plan should state an estimate", file: file, line: line)
    }
}
