@testable import CourierDomain
import Foundation
import Testing

@Suite("Courier onboarding domain")
struct DomainTests {
    @Test("Capacity combines weekly availability with transport and area profiles")
    func calculatesCapacity() throws {
        let bounds = try #require(WeeklyHoursBounds(minimum: 5, maximum: 60))
        let hours = try #require(WeeklyHours(value: 20, bounds: bounds))
        let capacity = try #require(CapacityConfiguration(
            baseStopsPerHour: 2.5,
            transportMultipliers: [.bicycle: 0.8, .scooter: 1, .car: 1.2],
            areaMultipliers: [.cityCenter: 1.1, .residential: 0.9, .mixed: 1]
        ))
        let config = OnboardingConfig(weeklyHoursBounds: bounds, capacity: capacity)
        let input = CapacityInput(transportMode: .car, serviceArea: .cityCenter, weeklyHours: hours)

        let result = CalculateDeliveryCapacityUseCase()(input, config: config)

        #expect(result.estimatedStops == 66)
    }

    @Test("A capacity configuration must cover every selectable option")
    func rejectsIncompleteConfiguration() {
        let value = CapacityConfiguration(
            baseStopsPerHour: 2,
            transportMultipliers: [.bicycle: 1],
            areaMultipliers: [.cityCenter: 1, .residential: 1, .mixed: 1]
        )

        #expect(value == nil)
    }

    @Test(arguments: ["12", "12.5", "12,5"])
    func parsesCommonHourFormats(text: String) throws {
        let value = try WeeklyHoursParser(locale: Locale(identifier: "uk_UA"))
            .parse(text, bounds: .standard)

        #expect(value.value >= 12)
        #expect(value.value <= 12.5)
    }

    @Test("Availability rejects partial numbers")
    func rejectsPartialNumbers() {
        #expect(throws: WeeklyHoursError.notANumber) {
            try WeeklyHoursParser(locale: Locale(identifier: "en_US"))
                .parse("20hours", bounds: .standard)
        }
    }

    @Test("The configured middle steps can be reordered")
    func acceptsReorderedMiddleSteps() throws {
        let steps = makeSteps(middle: [
            OnboardingStep(id: OnboardingStepID("hours"), kind: .weeklyHours),
            OnboardingStep(id: OnboardingStepID("area"), kind: .serviceArea(options: ServiceArea.allCases)),
            OnboardingStep(id: OnboardingStepID("transport"), kind: .transportMode(options: TransportMode.allCases))
        ])

        let flow = try OnboardingFlowValidator().validate(steps)

        #expect(flow.steps == steps)
    }

    @Test("The summary cannot run before all planning answers exist")
    func rejectsEarlySummary() {
        let steps = makeSteps(middle: [
            OnboardingStep(id: OnboardingStepID("summary"), kind: .capacitySummary),
            OnboardingStep(id: OnboardingStepID("area"), kind: .serviceArea(options: ServiceArea.allCases)),
            OnboardingStep(id: OnboardingStepID("hours"), kind: .weeklyHours)
        ], last: OnboardingStep(id: OnboardingStepID("transport"), kind: .transportMode(options: TransportMode.allCases)))

        #expect(throws: FlowValidationError.self) {
            try OnboardingFlowValidator().validate(steps)
        }
    }

    @Test("Answers remain available when navigation moves back and forward")
    func rewindsAndUpdatesAnswers() throws {
        let validated = try OnboardingFlowValidator().validate(makeSteps())
        var flow = OnboardingFlow(validated)
        _ = flow.advance(with: .acknowledged)
        _ = flow.advance(with: .transportMode(.bicycle))
        flow.rewind(to: 1)
        _ = flow.advance(with: .transportMode(.car))

        #expect(flow.session.transportMode == .car)
        #expect(flow.cursor == 2)
    }

    private func makeSteps(
        middle: [OnboardingStep] = [
            OnboardingStep(id: OnboardingStepID("transport"), kind: .transportMode(options: TransportMode.allCases)),
            OnboardingStep(id: OnboardingStepID("area"), kind: .serviceArea(options: ServiceArea.allCases)),
            OnboardingStep(id: OnboardingStepID("hours"), kind: .weeklyHours)
        ],
        last: OnboardingStep = OnboardingStep(id: OnboardingStepID("summary"), kind: .capacitySummary)
    ) -> [OnboardingStep] {
        [OnboardingStep(id: OnboardingStepID("welcome"), kind: .welcome)] + middle + [last]
    }
}
