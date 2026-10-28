import XCTest

/// End-to-end coverage of the behavior the Definition of Done previously asked a person to walk through by hand.
///
/// Each scenario is written only in the courier's vocabulary, so it states what should happen
/// rather than which element is tapped. The mechanics live in `OnboardingSteps` and the pages beneath it.
final class OnboardingFlowUITests: OnboardingUITestCase {
    func testBuildsAPlanFromWelcomeToSummary() {
        launchTheApp()
        startPlanning()
        chooseTransport(at: 0)
        confirmEveryEquipmentItem()
        chooseServiceArea(at: 0)
        enterWeeklyHours("20")

        expectADeliveryEstimate()
    }

    func testAChoiceStepWithholdsContinueUntilSomethingIsSelected() {
        launchTheApp()
        startPlanning()

        expectContinueUnavailable(on: .transportMode, because: "no transport is selected yet")

        transport.select(0)

        expectContinueAvailable(on: .transportMode)
    }

    func testEquipmentWithholdsContinueUntilEveryItemIsConfirmed() {
        launchTheApp()
        startPlanning()
        chooseTransport(at: 0)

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
        chooseTransport(at: 0)

        equipment.awaitAppearance().confirmEveryItem()
        expectContinueAvailable(on: .equipmentReadiness)

        changeTransport()
        chooseTransport(at: 2)

        expectContinueUnavailable(
            on: .equipmentReadiness,
            because: "a different transport must require its own equipment confirmation again"
        )
    }

    func testSystemBackKeepsAnEarlierAnswerAvailable() {
        launchTheApp()
        startPlanning()
        chooseTransport(at: 1)

        expectStep(.equipmentReadiness)
        goBack()

        expectContinueAvailable(on: .transportMode)
    }

    func testWeeklyHoursOutsideTheConfiguredBoundsKeepTheCourierOnTheStep() {
        launchTheApp()
        startPlanning()
        chooseTransport(at: 0)
        confirmEveryEquipmentItem()
        chooseServiceArea(at: 0)

        enterWeeklyHours("2")

        expectStep(.weeklyHours)

        // Appending a digit turns the rejected 2 into an accepted 20, which proves the step was
        // refusing the value rather than failing to accept input at all.
        weeklyHours.enterHours("0")
        weeklyHours.tapContinue()

        expectADeliveryEstimate()
    }

    func testEveryStepStaysUsableAtAccessibilityTextSizes() {
        launchTheAppAtAccessibilityTextSize()

        expectStepSurvivesLargeText(.welcome)
        startPlanning()

        expectStepSurvivesLargeText(.transportMode)
        chooseTransport(at: 0)

        expectStepSurvivesLargeText(.equipmentReadiness)
        confirmEveryEquipmentItem()

        expectStepSurvivesLargeText(.serviceArea)
        chooseServiceArea(at: 0)

        expectStepSurvivesLargeText(.weeklyHours)
        enterWeeklyHours("20")

        expectStepSurvivesLargeText(.capacitySummary)
        expectADeliveryEstimate()
    }

    func testStartingOverReturnsToTheFirstStep() {
        launchTheApp()
        startPlanning()
        chooseTransport(at: 0)
        confirmEveryEquipmentItem()
        chooseServiceArea(at: 0)
        enterWeeklyHours("20")

        startOver()

        expectStep(.welcome)
    }
}
