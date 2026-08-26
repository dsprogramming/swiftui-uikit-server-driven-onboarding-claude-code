@testable import CourierDomain
import Testing

@Suite("Onboarding flow")
struct OnboardingFlowTests {
    @Test("The configured middle steps can be reordered")
    func acceptsReorderedMiddleSteps() throws {
        let steps = makeSteps(middle: [
            OnboardingStep(id: OnboardingStepID("hours"), kind: .weeklyHours),
            OnboardingStep(id: OnboardingStepID("transport"), kind: .transportMode(options: TransportMode.allCases)),
            OnboardingStep(id: OnboardingStepID("equipment"), kind: .equipmentReadiness),
            OnboardingStep(id: OnboardingStepID("area"), kind: .serviceArea(options: ServiceArea.allCases)),
        ])

        let flow = try OnboardingFlowValidator().validate(steps)

        #expect(flow.steps == steps)
    }

    @Test("Equipment readiness cannot appear before transport selection")
    func rejectsEquipmentBeforeTransport() {
        let steps = makeSteps(middle: [
            OnboardingStep(id: OnboardingStepID("equipment"), kind: .equipmentReadiness),
            OnboardingStep(id: OnboardingStepID("transport"), kind: .transportMode(options: TransportMode.allCases)),
            OnboardingStep(id: OnboardingStepID("area"), kind: .serviceArea(options: ServiceArea.allCases)),
            OnboardingStep(id: OnboardingStepID("hours"), kind: .weeklyHours)
        ])

        #expect(throws: FlowValidationError.unsatisfiedRequirement(
            stepID: OnboardingStepID("equipment"),
            missing: [.transportMode]
        )) {
            try OnboardingFlowValidator().validate(steps)
        }
    }

    @Test("The summary cannot run before all planning answers exist")
    func rejectsEarlySummary() {
        let steps = makeSteps(middle: [
            OnboardingStep(id: OnboardingStepID("summary"), kind: .capacitySummary),
            OnboardingStep(id: OnboardingStepID("equipment"), kind: .equipmentReadiness),
            OnboardingStep(id: OnboardingStepID("area"), kind: .serviceArea(options: ServiceArea.allCases)),
            OnboardingStep(id: OnboardingStepID("hours"), kind: .weeklyHours)
        ], last: OnboardingStep(id: OnboardingStepID("transport"), kind: .transportMode(options: TransportMode.allCases)))

        #expect(throws: FlowValidationError.self) {
            try OnboardingFlowValidator().validate(steps)
        }
    }

    @Test("Changing transport after going back clears incompatible equipment readiness")
    func clearsReadinessWhenTransportChanges() throws {
        let validated = try OnboardingFlowValidator().validate(makeSteps())
        var flow = OnboardingFlow(validated)
        _ = flow.advance(with: .acknowledged)
        _ = flow.advance(with: .transportMode(.bicycle))
        let equipment = try makeEquipmentConfiguration()
        let readiness = try #require(EquipmentReadiness(
            transportMode: .bicycle,
            confirmedItems: Set(equipment.items(for: .bicycle)),
            configuration: equipment
        ))
        _ = flow.advance(with: .equipmentReadiness(readiness))
        flow.rewind(to: 1)
        _ = flow.advance(with: .transportMode(.car))

        #expect(flow.session.transportMode == .car)
        #expect(flow.session.equipmentReadiness == nil)
        #expect(flow.cursor == 2)
    }

    private func makeSteps(
        middle: [OnboardingStep] = [
            OnboardingStep(id: OnboardingStepID("transport"), kind: .transportMode(options: TransportMode.allCases)),
            OnboardingStep(id: OnboardingStepID("equipment"), kind: .equipmentReadiness),
            OnboardingStep(id: OnboardingStepID("area"), kind: .serviceArea(options: ServiceArea.allCases)),
            OnboardingStep(id: OnboardingStepID("hours"), kind: .weeklyHours)
        ],
        last: OnboardingStep = OnboardingStep(id: OnboardingStepID("summary"), kind: .capacitySummary)
    ) -> [OnboardingStep] {
        [OnboardingStep(id: OnboardingStepID("welcome"), kind: .welcome)] + middle + [last]
    }

    private func makeEquipmentConfiguration() throws -> EquipmentConfiguration {
        try #require(EquipmentConfiguration(requirements: [
            .bicycle: [.insulatedDeliveryBag, .phoneMount],
            .scooter: [.insulatedDeliveryBag, .protectiveHelmet],
            .car: [.insulatedDeliveryBag, .vehicleDocuments]
        ]))
    }
}
