import XCTest

/// End-to-end coverage of the behavior the Definition of Done previously asked a person to walk through by hand.
///
/// Each scenario is written only in the courier's vocabulary, so it states what should happen
/// rather than which element is tapped. The mechanics live in `OnboardingSteps` and the pages beneath it.
///
/// Expected estimates are worked out from the flow in the scenario's own comment,
/// so a reader can check the number without opening the calculator.
final class OnboardingFlowUITests: OnboardingUITestCase {
    // MARK: - The whole flow

    func testBuildsAPlanFromWelcomeToSummary() {
        launchTheApp()
        expectAPictureOfTheParcel()
        expectActionsSpanTheWidth(on: .welcome)
        startPlanning()
        expectActionsSpanTheWidth(on: .transport)
        choose(.bicycle)
        expectActionsSpanTheWidth(on: Transport.bicycle.equipment)
        confirmTheEquipment(for: .bicycle)
        expectActionsSpanTheWidth(on: .area)
        choose(.cityCenter)
        expectActionsSpanTheWidth(on: .hours)
        enterHours("20")
        expectActionsSpanTheWidth(on: .plan)

        // 20 hours × 2.4 stops per hour × 0.85 for a bicycle × 1.2 in the city center = 48.96, rounded down once.
        expectEstimatedStops(48, on: .plan)
    }

    func testSendingThePlanShowsTheCompletedPlan() {
        launchTheApp()
        startPlanning()
        answerEverything()

        sendThePlan()

        expectStep(.completion)
        expectEstimatedStops(48, on: .completion)
        expectNoWayBack(from: .completion)
    }

    func testPlanningAnotherWeekStartsWithNoAnswers() {
        launchTheApp()
        startPlanning()
        answerEverything(transport: .car, area: .residential)
        sendThePlan()

        planAnotherWeek()
        startPlanning()

        expectContinueUnavailable(on: .transport, because: "a new plan must not inherit the previous transport")
    }

    // MARK: - Each step's own rules

    func testAChoiceStepWithholdsContinueUntilSomethingIsSelected() {
        launchTheApp()
        startPlanning()

        expectContinueUnavailable(on: .transport, because: "no transport is selected yet")

        transport.select(Transport.bicycle.rawValue)

        expectContinueAvailable(on: .transport)
    }

    func testServiceAreaWithholdsContinueUntilSomethingIsSelected() {
        launchTheApp()
        startPlanning()
        choose(.bicycle)
        confirmTheEquipment(for: .bicycle)

        expectContinueUnavailable(on: .area, because: "no service area is selected yet")

        area.select(Area.cityCenter.rawValue)

        expectContinueAvailable(on: .area)
    }

    func testEquipmentWithholdsContinueUntilEveryItemIsConfirmed() {
        launchTheApp()
        startPlanning()
        choose(.bicycle)

        let page = equipment(for: .bicycle).awaitAppearance()
        let required = page.optionCount
        XCTAssertGreaterThan(required, 1, "The built-in flow should require more than one item")

        for index in 0..<(required - 1) {
            page.select(index)
            expectContinueUnavailable(on: Transport.bicycle.equipment, because: "item \(index + 1) of \(required) is confirmed")
        }

        page.select(required - 1)

        expectContinueAvailable(on: Transport.bicycle.equipment)
    }

    func testEveryTransportKeepsTheEquipmentConfirmedForIt() {
        launchTheApp()
        startPlanning()
        choose(.bicycle)
        confirmTheEquipment(for: .bicycle)
        expectStep(.area)
        goBack()

        changeTheTransport(from: .bicycle)
        choose(.car)

        expectContinueUnavailable(on: Transport.car.equipment, because: "a car has equipment of its own, and nobody confirmed it")

        changeTheTransport(from: .car)
        choose(.bicycle)

        expectContinueAvailable(on: Transport.bicycle.equipment)
    }

    func testHoursBelowTheMinimumKeepTheCourierOnTheStep() {
        launchTheApp()
        startPlanning()
        answerEverything(hours: "2")

        expectStep(.hours)

        // Appending a digit turns the rejected 2 into an accepted 20, which proves the step was
        // refusing the value rather than failing to accept input at all.
        hours.enter("0")
        hours.tapContinue()

        expectADeliveryEstimate()
    }

    func testHoursAboveTheMaximumAreRejectedAndFractionsAccepted() {
        launchTheApp()
        startPlanning()
        answerEverything(hours: "61")

        expectStep(.hours)

        replaceHours(with: "12.5")

        // 12.5 hours × 2.4 × 0.85 × 1.2 = 30.6, rounded down once.
        expectEstimatedStops(30, on: .plan)
    }

    // MARK: - Moving backward

    func testSystemBackKeepsAnEarlierAnswerAvailable() {
        launchTheApp()
        startPlanning()
        choose(.scooter)

        expectStep(Transport.scooter.equipment)
        goBack()

        expectContinueAvailable(on: .transport)
    }

    func testTurningTheDeviceKeepsTheStepAndItsAnswer() {
        launchTheApp()
        startPlanning()
        choose(.bicycle)
        confirmTheEquipment(for: .bicycle)
        choose(.cityCenter)
        hours.awaitAppearance().enter("20")

        turnTheDevice(to: .landscapeLeft)
        expectEnteredHours("20")
        expectActionsSpanTheWidth(on: .hours)

        turnTheDevice(to: .portrait)
        expectEnteredHours("20")
        hours.tapContinue()
        expectEstimatedStops(48, on: .plan)
    }

    func testStartingOverKeepsEarlierAnswersForReview() {
        launchTheApp()
        startPlanning()
        answerEverything()

        startOver()

        expectStep(.welcome)

        // Start over revisits the plan from the top, unlike Plan another week, which discards it.
        startPlanning()

        expectContinueAvailable(on: .transport)
    }

    // MARK: - A flow from the server

    func testAServerCanReorderTheSteps() {
        launchTheApp(configuredWith: .areaFirst)
        startPlanning()

        expectStep(.area)
        choose(.cityCenter)
        choose(.bicycle)
        confirmTheEquipment(for: .bicycle)
        enterHours("20")

        expectEstimatedStops(48, on: .plan)
    }

    func testANewQuestionAppearsOnlyWhenItsWholeConditionHolds() {
        launchTheApp(configuredWith: .newQuestions)
        startPlanning()
        choose(.car)
        choose(.cityCenter)

        // No code of the app knows this step; the optional one after it is of an unknown type and is left out.
        choose(1, on: .step("parking"))
        expectStep(Transport.car.equipment)

        // The transport is three screens back, and a bicycle is not asked where to park.
        changeTheTransport(from: .car)
        choose(.bicycle)
        choose(.cityCenter)
        confirmTheEquipment(for: .bicycle)
        enterHours("20")

        expectEstimatedStops(48, on: .plan)
    }

    func testARequiredStepTheAppDoesNotKnowAsksForAnUpdate() {
        launchTheApp(configuredWith: .unknownStep, expecting: .updateRequired)

        expectNoWayBack(from: .updateRequired)
        expectContinueAvailable(on: .updateRequired)
    }

    func testAnUnsupportedFlowIsReplacedByTheBuiltInOne() {
        launchTheApp(configuredWith: .unsupportedVersion)
        startPlanning()

        // The fixture has only two steps, so every question here comes from the built-in flow.
        answerEverything()

        expectEstimatedStops(48, on: .plan)
    }

    func testTheLimitsOfTheHoursComeFromTheFlow() {
        launchTheApp(configuredWith: .narrowHours)
        startPlanning()
        answerEverything()

        expectStep(.hours)

        replaceHours(with: "10")

        // 10 hours × 2 stops per hour, and nothing else is a factor in this flow.
        expectEstimatedStops(20, on: .plan)
    }

    // MARK: - An answer to the plan

    func testAPlanThatWasNotSentCanBeSentAgain() {
        answerThePlans(with: .failed)
        launchTheApp()
        startPlanning()
        answerEverything()

        sendThePlan()

        expectAMessage(on: .plan)
        expectEstimatedStops(48, on: .plan)

        sendThePlan()

        expectEstimatedStops(48, on: .completion)
    }

    func testARejectedAnswerOpensItsStep() {
        answerThePlans(with: .rejected(step: "area"))
        launchTheApp()
        startPlanning()
        answerEverything()

        sendThePlan()

        expectAMessage(on: .area)
        area.select(Area.residential.rawValue)
        expectNoMessage(on: .area)
        area.tapContinue()

        expectEnteredHours("20")
        hours.tapContinue()

        // 20 hours × 2.4 stops per hour × 0.85 for a bicycle × 0.9 in a residential area = 36.72, rounded down once.
        expectEstimatedStops(36, on: .plan)
        sendThePlan()
        expectStep(.completion)
    }

    func testAnOutdatedFlowIsLoadedAgainWithTheAnswersThatFit() {
        answerThePlans(with: .flowOutOfDate)
        launchTheApp()
        startPlanning()
        answerEverything()

        sendThePlan()

        // The app loads the same flow again, so every answer fits and only the check is left.
        expectAMessage(on: .plan)
        expectEstimatedStops(48, on: .plan)
        goBack()
        expectEnteredHours("20")
    }

    func testGoingBackWhileThePlanIsSentReturnsToTheAnswers() {
        answerThePlans(with: .waiting)
        launchTheApp()
        startPlanning()
        answerEverything()

        sendThePlan()

        expectContinueUnavailable(on: .plan, because: "the plan is already on its way")
        goBack()
        replaceHours(with: "30")

        // 30 hours × 2.4 stops per hour × 0.85 for a bicycle × 1.2 in the city center = 73.44, rounded down once.
        expectEstimatedStops(73, on: .plan)
        sendThePlan()
        expectEstimatedStops(73, on: .completion)
    }

    // MARK: - Accessibility

    func testALongListFromTheFlowScrollsUnderAPinnedContinue() {
        launchTheApp(configuredWith: .longList)
        startPlanning()
        choose(.bicycle)

        let screen = Transport.bicycle.equipment
        expectEveryOptionCanBeScrolledTo(on: screen)
        expectContinueUnavailable(on: screen, because: "No item is confirmed yet")

        turnTheDevice(to: .landscapeLeft)
        expectEveryOptionCanBeScrolledTo(on: screen)
        turnTheDevice(to: .portrait)

        confirmTheEquipment(for: .bicycle)
        expectStep(.area)
    }

    func testEveryStepStaysUsableAtAccessibilityTextSizes() {
        launchTheAppAtAccessibilityTextSize()

        expectStepSurvivesLargeText(.welcome)
        startPlanning()

        expectStepSurvivesLargeText(.transport)
        expectEveryOptionCanBeScrolledTo(on: .transport)
        choose(.bicycle)

        expectStepSurvivesLargeText(Transport.bicycle.equipment)
        expectEveryOptionCanBeScrolledTo(on: Transport.bicycle.equipment)
        confirmTheEquipment(for: .bicycle)

        expectStepSurvivesLargeText(.area)
        expectEveryOptionCanBeScrolledTo(on: .area)
        choose(.cityCenter)

        expectStepSurvivesLargeText(.hours)
        enterHours("20")

        expectStepSurvivesLargeText(.plan)
        sendThePlan()

        expectStepSurvivesLargeText(.completion)
        expectADeliveryEstimateOnCompletion()
    }
}

private extension OnboardingFlowUITests {
    /// The large-text walkthrough checks layout rather than arithmetic, so it only needs a number to be there.
    func expectADeliveryEstimateOnCompletion(file: StaticString = #filePath, line: UInt = #line) {
        let page = completion.awaitAppearance(file: file, line: line)
        XCTAssertNotNil(page.estimatedStops, "The completed plan should state an estimate", file: file, line: line)
    }
}
