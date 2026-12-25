import CourierData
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

    var transport: ChoicePage { ChoicePage(app: app, screen: .transport) }

    var area: ChoicePage { ChoicePage(app: app, screen: .area) }

    var hours: InputPage { InputPage(app: app, screen: .hours) }

    var plan: PlanPage { PlanPage(app: app) }

    var completion: CompletionPage { CompletionPage(app: app) }

    func equipment(for transport: Transport) -> ChoicePage { ChoicePage(app: app, screen: transport.equipment) }
}

// MARK: - What the courier does

extension OnboardingSteps {
    func launchTheApp(
        expecting screen: AccessibilityID.Screen = .welcome,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        app.launchEnvironment[AutomationEnvironment.animationsKey] = AutomationEnvironment.off
        app.launch()
        XCTAssertTrue(
            app.staticTexts[screen.identifier].appears(within: .launch),
            "The screen \(screen.identifier) never appeared",
            file: file,
            line: line
        )
    }

    /// Launches with the flow replaced, the way a server could have sent it.
    func launchTheApp(
        configuredWith fixture: ConfigurationFixture,
        expecting screen: AccessibilityID.Screen = .welcome,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        do {
            app.launchEnvironment[EnvironmentFlowLoader.environmentKey] = try fixture.contents()
        } catch {
            XCTFail("\(error)", file: file, line: line)
            return
        }
        launchTheApp(expecting: screen, file: file, line: line)
    }

    /// Decides what becomes of the first plans the courier sends; every later one is accepted.
    func answerThePlans(with results: EnvironmentPlanSender.Scripted...) {
        app.launchEnvironment[EnvironmentPlanSender.environmentKey] = EnvironmentPlanSender.environmentValue(results)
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

    func choose(_ option: Transport, file: StaticString = #filePath, line: UInt = #line) {
        choose(option.rawValue, on: .transport, file: file, line: line)
    }

    func choose(_ option: Area, file: StaticString = #filePath, line: UInt = #line) {
        choose(option.rawValue, on: .area, file: file, line: line)
    }

    /// Answers a question by the position of its option, for one the built-in flow does not have.
    func choose(_ index: Int, on screen: AccessibilityID.Screen, file: StaticString = #filePath, line: UInt = #line) {
        let page = ChoicePage(app: app, screen: screen).awaitAppearance(file: file, line: line)
        page.select(index)
        page.tapContinue()
    }

    func confirmTheEquipment(for transport: Transport, file: StaticString = #filePath, line: UInt = #line) {
        let page = equipment(for: transport).awaitAppearance(file: file, line: line)
        page.selectEveryOption()
        page.tapContinue()
    }

    func changeTheTransport(from transport: Transport, file: StaticString = #filePath, line: UInt = #line) {
        equipment(for: transport).awaitAppearance(file: file, line: line).changeTheChoice()
    }

    func enterHours(_ value: String, file: StaticString = #filePath, line: UInt = #line) {
        let page = hours.awaitAppearance(file: file, line: line)
        page.enter(value)
        page.tapContinue()
    }

    /// Clears what the field holds before typing, unlike `enterHours`, which appends.
    func replaceHours(with value: String, file: StaticString = #filePath, line: UInt = #line) {
        let page = hours.awaitAppearance(file: file, line: line)
        page.replace(with: value)
        page.tapContinue()
    }

    /// The four questions of the built-in flow, up to the plan.
    func answerEverything(
        transport: Transport = .bicycle,
        area: Area = .cityCenter,
        hours: String = "20",
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        choose(transport, file: file, line: line)
        confirmTheEquipment(for: transport, file: file, line: line)
        choose(area, file: file, line: line)
        enterHours(hours, file: file, line: line)
    }

    func startOver(file: StaticString = #filePath, line: UInt = #line) {
        plan.awaitAppearance(file: file, line: line).startOver()
    }

    /// Also the way to try again, because it is the same button.
    func sendThePlan(file: StaticString = #filePath, line: UInt = #line) {
        plan.awaitAppearance(file: file, line: line).sendPlan()
    }

    func planAnotherWeek(file: StaticString = #filePath, line: UInt = #line) {
        completion.awaitAppearance(file: file, line: line).planAnotherWeek()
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
            "Continue should be available on the \(screen.identifier) screen",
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
            "Continue must stay reachable on the \(screen.identifier) screen",
            file: file,
            line: line
        )
        XCTAssertTrue(
            page.hasScrollableContent,
            "The \(screen.identifier) screen must scroll its content rather than compress it",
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
        XCTAssertFalse(frames.isEmpty, "The \(screen.identifier) screen offers no action", file: file, line: line)
        for frame in frames {
            XCTAssertEqual(
                frame.width,
                expectedWidth,
                accuracy: 1,
                "An action on the \(screen.identifier) screen does not span the width",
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
        XCTAssertGreaterThan(count, 0, "The \(screen.identifier) screen offers no option", file: file, line: line)
        for index in Array(0..<count) + [0] {
            XCTAssertTrue(
                page.revealOption(index),
                "Option \(index) of the \(screen.identifier) screen cannot be scrolled into view",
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

    func expectEnteredHours(_ value: String, file: StaticString = #filePath, line: UInt = #line) {
        let page = hours.awaitAppearance(file: file, line: line)
        XCTAssertEqual(page.enteredText, value, "The entered hours were lost", file: file, line: line)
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
        XCTAssertEqual(page.estimatedStops, stops, "The \(screen.identifier) screen states the wrong estimate", file: file, line: line)
    }

    /// A message about the plan, on the step where the courier can do something about it.
    func expectAMessage(on screen: AccessibilityID.Screen, file: StaticString = #filePath, line: UInt = #line) {
        let page = ScreenPage(app: app, screen: screen).awaitAppearance(file: file, line: line)
        XCTAssertTrue(page.message.appears(within: .screen), "The \(screen.identifier) screen says nothing", file: file, line: line)
    }

    func expectNoMessage(on screen: AccessibilityID.Screen, file: StaticString = #filePath, line: UInt = #line) {
        let page = ScreenPage(app: app, screen: screen).awaitAppearance(file: file, line: line)
        XCTAssertFalse(page.message.exists, "The \(screen.identifier) screen still shows a message", file: file, line: line)
    }

    /// The completed plan replaces the whole stack, so nothing above it leads back into the flow.
    func expectNoWayBack(
        from screen: AccessibilityID.Screen,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let page = ScreenPage(app: app, screen: screen).awaitAppearance(file: file, line: line)
        XCTAssertFalse(page.offersBack, "The \(screen.identifier) screen should offer no way back", file: file, line: line)
    }
}
