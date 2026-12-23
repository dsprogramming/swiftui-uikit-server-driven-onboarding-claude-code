import XCTest

/// End-to-end coverage of the behavior the Definition of Done previously asked a person to walk through by hand.
///
/// Each scenario is written only in the courier's vocabulary, so it states what should happen
/// rather than which element is tapped. The mechanics live in `OnboardingSteps` and the pages beneath it.
///
/// Expected estimates are worked out from the configuration in the scenario's own comment,
/// so a reader can check the number without opening the calculator.
final class OnboardingFlowUITests: OnboardingUITestCase {
    // MARK: - The whole flow

    func testBuildsAPlanFromWelcomeToSummary() {
        launchTheApp()
        expectAPictureOfTheParcel()
        expectActionsSpanTheWidth(on: .welcome)
        startPlanning()
        expectActionsSpanTheWidth(on: .transportMode)
        chooseTransport(at: BundledOption.bicycle)
        expectActionsSpanTheWidth(on: .equipmentReadiness)
        confirmEveryEquipmentItem()
        expectActionsSpanTheWidth(on: .serviceArea)
        chooseServiceArea(at: BundledOption.cityCenter)
        expectActionsSpanTheWidth(on: .weeklyHours)
        enterWeeklyHours("20")
        expectActionsSpanTheWidth(on: .capacitySummary)

        // 20 hours × 2.4 stops per hour × 0.85 for a bicycle × 1.2 in the city center = 48.96, rounded down once.
        expectEstimatedStops(48, on: .capacitySummary)
    }

    func testFinishingSetupShowsTheCompletedPlan() {
        launchTheApp()
        startPlanning()
        chooseTransport(at: BundledOption.bicycle)
        confirmEveryEquipmentItem()
        chooseServiceArea(at: BundledOption.cityCenter)
        enterWeeklyHours("20")

        finishSetup()

        expectStep(.setupComplete)
        expectEstimatedStops(48, on: .setupComplete)
        expectNoWayBack(from: .setupComplete)
    }

    func testPlanningAnotherWeekStartsWithNoAnswers() {
        launchTheApp()
        startPlanning()
        chooseTransport(at: BundledOption.car)
        confirmEveryEquipmentItem()
        chooseServiceArea(at: BundledOption.residential)
        enterWeeklyHours("20")
        finishSetup()

        planAnotherWeek()
        startPlanning()

        expectContinueUnavailable(on: .transportMode, because: "a new plan must not inherit the previous transport")
    }

    // MARK: - Each step's own rules

    func testAChoiceStepWithholdsContinueUntilSomethingIsSelected() {
        launchTheApp()
        startPlanning()

        expectContinueUnavailable(on: .transportMode, because: "no transport is selected yet")

        transport.select(BundledOption.bicycle)

        expectContinueAvailable(on: .transportMode)
    }

    func testServiceAreaWithholdsContinueUntilSomethingIsSelected() {
        launchTheApp()
        startPlanning()
        chooseTransport(at: BundledOption.bicycle)
        confirmEveryEquipmentItem()

        expectContinueUnavailable(on: .serviceArea, because: "no service area is selected yet")

        serviceArea.select(BundledOption.cityCenter)

        expectContinueAvailable(on: .serviceArea)
    }

    func testEquipmentWithholdsContinueUntilEveryItemIsConfirmed() {
        launchTheApp()
        startPlanning()
        chooseTransport(at: BundledOption.bicycle)

        let required = equipment.awaitAppearance().requiredItemCount
        XCTAssertGreaterThan(required, 1, "The bundled configuration should require more than one item")

        for index in 0..<(required - 1) {
            equipment.confirmItem(index)
            expectContinueUnavailable(on: .equipmentReadiness, because: "item \(index + 1) of \(required) is confirmed")
        }

        equipment.confirmItem(required - 1)

        expectContinueAvailable(on: .equipmentReadiness)
    }

    func testChangingTransportClearsEquipmentReadiness() {
        launchTheApp()
        startPlanning()
        chooseTransport(at: BundledOption.bicycle)

        equipment.awaitAppearance().confirmEveryItem()
        expectContinueAvailable(on: .equipmentReadiness)

        changeTransport()
        chooseTransport(at: BundledOption.car)

        expectContinueUnavailable(
            on: .equipmentReadiness,
            because: "a different transport must require its own equipment confirmation again"
        )
    }

    func testWeeklyHoursBelowTheMinimumKeepTheCourierOnTheStep() {
        launchTheApp()
        startPlanning()
        chooseTransport(at: BundledOption.bicycle)
        confirmEveryEquipmentItem()
        chooseServiceArea(at: BundledOption.cityCenter)

        enterWeeklyHours("2")

        expectStep(.weeklyHours)

        // Appending a digit turns the rejected 2 into an accepted 20, which proves the step was
        // refusing the value rather than failing to accept input at all.
        weeklyHours.enterHours("0")
        weeklyHours.tapContinue()

        expectADeliveryEstimate()
    }

    func testWeeklyHoursAboveTheMaximumAreRejectedAndFractionsAccepted() {
        launchTheApp()
        startPlanning()
        chooseTransport(at: BundledOption.bicycle)
        confirmEveryEquipmentItem()
        chooseServiceArea(at: BundledOption.cityCenter)

        enterWeeklyHours("61")

        expectStep(.weeklyHours)

        replaceWeeklyHours(with: "12.5")

        // 12.5 hours × 2.4 × 0.85 × 1.2 = 30.6, rounded down once.
        expectEstimatedStops(30, on: .capacitySummary)
    }

    // MARK: - Moving backward

    func testSystemBackKeepsAnEarlierAnswerAvailable() {
        launchTheApp()
        startPlanning()
        chooseTransport(at: BundledOption.scooter)

        expectStep(.equipmentReadiness)
        goBack()

        expectContinueAvailable(on: .transportMode)
    }

    func testTurningTheDeviceKeepsTheStepAndItsAnswer() {
        launchTheApp()
        startPlanning()
        chooseTransport(at: BundledOption.bicycle)
        confirmEveryEquipmentItem()
        chooseServiceArea(at: BundledOption.cityCenter)
        weeklyHours.awaitAppearance().enterHours("20")

        turnTheDevice(to: .landscapeLeft)
        expectEnteredHours("20")
        expectActionsSpanTheWidth(on: .weeklyHours)

        turnTheDevice(to: .portrait)
        expectEnteredHours("20")
        weeklyHours.tapContinue()
        expectEstimatedStops(48, on: .capacitySummary)
    }

    func testStartingOverKeepsEarlierAnswersForReview() {
        launchTheApp()
        startPlanning()
        chooseTransport(at: BundledOption.bicycle)
        confirmEveryEquipmentItem()
        chooseServiceArea(at: BundledOption.cityCenter)
        enterWeeklyHours("20")

        startOver()

        expectStep(.welcome)

        // Start over revisits the plan from the top, unlike Plan another week, which discards it.
        startPlanning()

        expectContinueAvailable(on: .transportMode)
    }

    // MARK: - Configuration

    func testAConfigurationCanReorderTheMiddleSteps() {
        launchTheApp(configuredWith: .areaFirstFlow)
        startPlanning()

        expectStep(.serviceArea)
        chooseServiceArea(at: BundledOption.cityCenter)
        chooseTransport(at: BundledOption.bicycle)
        confirmEveryEquipmentItem()
        enterWeeklyHours("20")

        expectEstimatedStops(48, on: .capacitySummary)
    }

    func testAnUnsupportedFlowDiscardsTheWholeConfiguration() {
        launchTheApp(configuredWith: .unsupportedFlowVersion, .narrowWeeklyHours)
        startPlanning()

        // The flow fixture lists two steps under an unsupported version, so the built-in definition restores all six.
        chooseTransport(at: BundledOption.bicycle)
        confirmEveryEquipmentItem()
        chooseServiceArea(at: BundledOption.cityCenter)

        // On its own, the narrow configuration rejects 20 hours (testConfiguredHourBoundsApplyToTheWeeklyHoursStep).
        // Accepting them here proves the fallback replaced the valid configuration section together with the broken flow.
        enterWeeklyHours("20")

        // The built-in coefficients: 20 × 2.4 × 0.85 × 1.2 = 48.96, rounded down once.
        expectEstimatedStops(48, on: .capacitySummary)
    }

    func testConfiguredHourBoundsApplyToTheWeeklyHoursStep() {
        launchTheApp(configuredWith: .narrowWeeklyHours)
        startPlanning()
        chooseTransport(at: BundledOption.bicycle)
        confirmEveryEquipmentItem()
        chooseServiceArea(at: BundledOption.cityCenter)

        enterWeeklyHours("20")

        expectStep(.weeklyHours)

        replaceWeeklyHours(with: "10")

        // 10 hours × 2 stops per hour, with every multiplier at 1 in this configuration.
        expectEstimatedStops(20, on: .capacitySummary)
    }

    // MARK: - Accessibility

    func testALongListFromTheConfigurationScrollsUnderAPinnedContinue() {
        launchTheApp(configuredWith: .longList)
        startPlanning()
        chooseTransport(at: BundledOption.bicycle)

        expectEveryOptionCanBeScrolledTo(on: .equipmentReadiness)
        expectContinueUnavailable(on: .equipmentReadiness, because: "No item is confirmed yet")

        turnTheDevice(to: .landscapeLeft)
        expectEveryOptionCanBeScrolledTo(on: .equipmentReadiness)
        turnTheDevice(to: .portrait)

        confirmEveryEquipmentItem()
        expectStep(.serviceArea)
    }

    func testEveryStepStaysUsableAtAccessibilityTextSizes() {
        launchTheAppAtAccessibilityTextSize()

        expectStepSurvivesLargeText(.welcome)
        startPlanning()

        expectStepSurvivesLargeText(.transportMode)
        expectEveryOptionCanBeScrolledTo(on: .transportMode)
        chooseTransport(at: BundledOption.bicycle)

        expectStepSurvivesLargeText(.equipmentReadiness)
        expectEveryOptionCanBeScrolledTo(on: .equipmentReadiness)
        confirmEveryEquipmentItem()

        expectStepSurvivesLargeText(.serviceArea)
        expectEveryOptionCanBeScrolledTo(on: .serviceArea)
        chooseServiceArea(at: BundledOption.cityCenter)

        expectStepSurvivesLargeText(.weeklyHours)
        enterWeeklyHours("20")

        expectStepSurvivesLargeText(.capacitySummary)
        finishSetup()

        expectStepSurvivesLargeText(.setupComplete)
        expectADeliveryEstimateOnCompletion()
    }
}

private extension OnboardingFlowUITests {
    /// The large-text walkthrough checks layout rather than arithmetic, so it only needs a number to be there.
    func expectADeliveryEstimateOnCompletion(file: StaticString = #filePath, line: UInt = #line) {
        let page = setupComplete.awaitAppearance(file: file, line: line)
        XCTAssertNotNil(page.estimatedStops, "The completed plan should state an estimate", file: file, line: line)
    }
}
