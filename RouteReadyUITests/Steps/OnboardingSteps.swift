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

    var setupComplete: SetupCompletePage { SetupCompletePage(app: app) }
}

// MARK: - Where options sit

/// The position of an option in the bundled configuration, so a scenario names what it picks.
///
/// Rows are addressed by position because the configuration decides which options exist and in what order.
/// These names hold for the bundled configuration and for every fixture in `Fixtures/`, which keep its option order.
enum BundledOption {
    static let bicycle = 0
    static let scooter = 1
    static let car = 2

    static let cityCenter = 0
    static let residential = 1
}

// MARK: - What the courier does

extension OnboardingSteps {
    func launchTheApp(file: StaticString = #filePath, line: UInt = #line) {
        app.launchEnvironment[AutomationEnvironment.animationsKey] = AutomationEnvironment.off
        app.launch()
        XCTAssertTrue(
            app.staticTexts[AccessibilityID.Screen.welcome.identifier].appears(within: .launch),
            "The welcome step never appeared",
            file: file,
            line: line
        )
    }

    /// Launches with configuration sections replaced, the way a server could have sent them.
    func launchTheApp(
        configuredWith fixtures: ConfigurationFixture...,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        for fixture in fixtures {
            do {
                app.launchEnvironment[fixture.environmentKey] = try fixture.contents()
            } catch {
                XCTFail("\(error)", file: file, line: line)
                return
            }
        }
        launchTheApp(file: file, line: line)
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

    /// Clears what the field holds before typing, unlike `enterWeeklyHours`, which appends.
    func replaceWeeklyHours(with value: String, file: StaticString = #filePath, line: UInt = #line) {
        let page = weeklyHours.awaitAppearance(file: file, line: line)
        page.replaceHours(with: value)
        page.tapContinue()
    }

    func startOver(file: StaticString = #filePath, line: UInt = #line) {
        plan.awaitAppearance(file: file, line: line).startOver()
    }

    func finishSetup(file: StaticString = #filePath, line: UInt = #line) {
        plan.awaitAppearance(file: file, line: line).finishSetup()
    }

    func planAnotherWeek(file: StaticString = #filePath, line: UInt = #line) {
        setupComplete.awaitAppearance(file: file, line: line).planAnotherWeek()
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

    /// Every action spans the column of the step, or half of it where two share a line, so its width never depends on the length of its title.
    func expectActionsSpanTheWidth(
        on screen: AccessibilityID.Screen,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let page = ScreenPage(app: app, screen: screen).awaitAppearance(file: file, line: line)
        let reading = page.read(file: file, line: line)
        let window = reading.window
        let widest = window.width > window.height ? ScreenPage.widthBesidePicture : ScreenPage.widthUnderPicture
        let columnWidth = min(window.width - 2 * ScreenPage.horizontalMargin, widest)
        let frames = reading.actionFrames
        let isOneLine = frames.count > 1 && frames.allSatisfy { $0.minY == frames[0].minY }
        let expectedWidth = isOneLine ? (columnWidth - ScreenPage.betweenButtons) / 2 : columnWidth
        XCTAssertFalse(frames.isEmpty, "The \(screen.rawValue) step offers no action", file: file, line: line)
        for frame in frames {
            XCTAssertEqual(
                frame.width,
                expectedWidth,
                accuracy: 1,
                "An action on the \(screen.rawValue) step does not span the width",
                file: file,
                line: line
            )
        }
    }

    /// Goes through the whole list and back, so neither end can be out of reach, with Continue staying where it is.
    func expectEveryOptionCanBeScrolledTo(
        on screen: AccessibilityID.Screen,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let page = ScreenPage(app: app, screen: screen).awaitAppearance(file: file, line: line)
        let count = page.optionCount
        XCTAssertGreaterThan(count, 0, "The \(screen.rawValue) step offers no option", file: file, line: line)
        for index in Array(0..<count) + [0] {
            XCTAssertTrue(
                page.revealOption(index),
                "Option \(index) of the \(screen.rawValue) step cannot be scrolled into view",
                file: file,
                line: line
            )
            XCTAssertTrue(page.isContinueReachable, "Continue left the screen while scrolling", file: file, line: line)
        }
    }

    /// Checks that the parcel is really drawn, on a screen where every window has room for it.
    func expectAPictureOfTheParcel(file: StaticString = #filePath, line: UInt = #line) {
        let share = app.screenshot().shareOfParcelColour
        XCTAssertGreaterThan(share, 0.01, "The picture is missing from the screen", file: file, line: line)
    }

    /// A tablet and an unfolded phone rearrange the step. Other phones stay upright, and the step stays as it was.
    func turnTheDevice(to orientation: UIDeviceOrientation) {
        XCUIDevice.shared.orientation = orientation
    }

    func expectEnteredHours(_ hours: String, file: StaticString = #filePath, line: UInt = #line) {
        let page = weeklyHours.awaitAppearance(file: file, line: line)
        XCTAssertEqual(page.enteredHours, hours, "The entered hours were lost", file: file, line: line)
    }

    func expectADeliveryEstimate(file: StaticString = #filePath, line: UInt = #line) {
        let page = plan.awaitAppearance(file: file, line: line)
        XCTAssertNotNil(page.estimatedStops, "The plan should state an estimate in whole stops", file: file, line: line)
    }

    /// Checks the number itself, which is what the configuration's coefficients and the courier's answers produce.
    func expectEstimatedStops(
        _ stops: Int,
        on screen: AccessibilityID.Screen,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let page = ScreenPage(app: app, screen: screen).awaitAppearance(file: file, line: line)
        XCTAssertEqual(page.estimatedStops, stops, "The \(screen.rawValue) step states the wrong estimate", file: file, line: line)
    }

    /// The completed plan replaces the whole stack, so nothing above it leads back into the flow.
    func expectNoWayBack(
        from screen: AccessibilityID.Screen,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let page = ScreenPage(app: app, screen: screen).awaitAppearance(file: file, line: line)
        XCTAssertFalse(page.offersBack, "The \(screen.rawValue) step should offer no way back", file: file, line: line)
    }
}
