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

        #expect(throws: FlowValidationError.summaryMustBeLast) {
            try OnboardingFlowValidator().validate(steps)
        }
    }

    @Test("An empty flow is rejected")
    func rejectsEmptyFlow() {
        #expect(throws: FlowValidationError.emptyFlow) {
            try OnboardingFlowValidator().validate([])
        }
    }

    @Test("A flow missing a supported step kind is rejected")
    func rejectsIncompleteStepCount() {
        let steps = makeSteps(middle: [
            OnboardingStep(id: OnboardingStepID("transport"), kind: .transportMode(options: TransportMode.allCases)),
            OnboardingStep(id: OnboardingStepID("equipment"), kind: .equipmentReadiness),
            OnboardingStep(id: OnboardingStepID("area"), kind: .serviceArea(options: ServiceArea.allCases))
        ])

        #expect(throws: FlowValidationError.unexpectedStepCount(expected: 6, actual: 5)) {
            try OnboardingFlowValidator().validate(steps)
        }
    }

    @Test("A repeated step ID is rejected")
    func rejectsDuplicateStepID() {
        let steps = makeSteps(middle: [
            OnboardingStep(id: OnboardingStepID("transport"), kind: .transportMode(options: TransportMode.allCases)),
            OnboardingStep(id: OnboardingStepID("equipment"), kind: .equipmentReadiness),
            OnboardingStep(id: OnboardingStepID("equipment"), kind: .serviceArea(options: ServiceArea.allCases)),
            OnboardingStep(id: OnboardingStepID("hours"), kind: .weeklyHours)
        ])

        #expect(throws: FlowValidationError.duplicateStepID(OnboardingStepID("equipment"))) {
            try OnboardingFlowValidator().validate(steps)
        }
    }

    @Test("A step kind appearing twice is rejected")
    func rejectsDuplicateStepKind() {
        let steps = makeSteps(middle: [
            OnboardingStep(id: OnboardingStepID("transport"), kind: .transportMode(options: TransportMode.allCases)),
            OnboardingStep(id: OnboardingStepID("equipment"), kind: .equipmentReadiness),
            OnboardingStep(id: OnboardingStepID("area"), kind: .serviceArea(options: ServiceArea.allCases)),
            OnboardingStep(id: OnboardingStepID("second-area"), kind: .serviceArea(options: ServiceArea.allCases))
        ])

        #expect(throws: FlowValidationError.duplicateStepKind(stepID: OnboardingStepID("second-area"))) {
            try OnboardingFlowValidator().validate(steps)
        }
    }

    @Test("A flow that does not open with the welcome step is rejected")
    func rejectsFlowNotStartingWithWelcome() {
        let steps = [
            OnboardingStep(id: OnboardingStepID("transport"), kind: .transportMode(options: TransportMode.allCases)),
            OnboardingStep(id: OnboardingStepID("welcome"), kind: .welcome),
            OnboardingStep(id: OnboardingStepID("equipment"), kind: .equipmentReadiness),
            OnboardingStep(id: OnboardingStepID("area"), kind: .serviceArea(options: ServiceArea.allCases)),
            OnboardingStep(id: OnboardingStepID("hours"), kind: .weeklyHours),
            OnboardingStep(id: OnboardingStepID("summary"), kind: .capacitySummary)
        ]

        #expect(throws: FlowValidationError.welcomeMustBeFirst) {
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
        #expect(flow.depth == 2)
    }

    @Test("A step whose condition is not met is skipped")
    func skipsAStepWhoseConditionIsNotMet() {
        var flow = makeFlowAskingOnlyCarsForAnArea()

        let visited = finish(&flow, transportMode: .bicycle)

        #expect(visited == ["welcome", "transport", "hours", "summary"])
        #expect(flow.depth == 3)
    }

    @Test("A step whose condition is met is shown")
    func showsAStepWhoseConditionIsMet() {
        var flow = makeFlowAskingOnlyCarsForAnArea()

        let visited = finish(&flow, transportMode: .car)

        #expect(visited == ["welcome", "transport", "area", "hours", "summary"])
    }

    @Test("Rewinding past a skipped step returns to the step the courier saw")
    func rewindsToTheVisibleStepPastASkippedOne() {
        // Given
        var flow = makeFlowAskingOnlyCarsForAnArea()
        _ = finish(&flow, transportMode: .bicycle)

        // When
        flow.rewind(to: 2)

        // Then
        #expect(flow.currentStep.id == OnboardingStepID("hours"))
        #expect(flow.advance(with: .acknowledged)?.id == OnboardingStepID("summary"))
    }

    @Test("Another answer to an earlier step works out the path again")
    func worksOutThePathAgainAfterAChangedAnswer() {
        // Given
        var flow = makeFlowAskingOnlyCarsForAnArea()
        _ = finish(&flow, transportMode: .bicycle)

        // When
        flow.rewind(to: 1)

        // Then
        #expect(flow.advance(with: .transportMode(.car))?.id == OnboardingStepID("area"))
    }

    @Test("A step cannot need the answer of a conditional one")
    func rejectsARequirementOnAConditionalStep() {
        let steps = makeSteps(middle: [
            OnboardingStep(id: OnboardingStepID("transport"), kind: .transportMode(options: TransportMode.allCases)),
            OnboardingStep(id: OnboardingStepID("equipment"), kind: .equipmentReadiness),
            OnboardingStep(
                id: OnboardingStepID("area"),
                kind: .serviceArea(options: ServiceArea.allCases),
                condition: StepCondition(transportModes: [.car])
            ),
            OnboardingStep(id: OnboardingStepID("hours"), kind: .weeklyHours)
        ])

        #expect(throws: FlowValidationError.unsatisfiedRequirement(
            stepID: OnboardingStepID("summary"),
            missing: [.serviceArea]
        )) {
            try OnboardingFlowValidator().validate(steps)
        }
    }

    @Test("Restarting returns to the first step and discards every answer")
    func restartDiscardsTheSession() throws {
        var flow = OnboardingFlow(try OnboardingFlowValidator().validate(makeSteps()))
        _ = flow.advance(with: .acknowledged)
        _ = flow.advance(with: .transportMode(.scooter))

        flow.restart()

        #expect(flow.depth == 0)
        #expect(flow.session == OnboardingSession())
    }

    @Test("Rewinding keeps every answer so an earlier step can be revisited")
    func rewindKeepsTheSession() throws {
        var flow = OnboardingFlow(try OnboardingFlowValidator().validate(makeSteps()))
        _ = flow.advance(with: .acknowledged)
        _ = flow.advance(with: .transportMode(.scooter))

        flow.rewind(to: 0)

        #expect(flow.depth == 0)
        #expect(flow.session.transportMode == .scooter)
    }

    /// Built without the validator, because no valid flow of the current contract can hold a conditional step.
    private func makeFlowAskingOnlyCarsForAnArea() -> OnboardingFlow {
        OnboardingFlow(ValidatedFlow(steps: makeSteps(middle: [
            OnboardingStep(id: OnboardingStepID("transport"), kind: .transportMode(options: TransportMode.allCases)),
            OnboardingStep(
                id: OnboardingStepID("area"),
                kind: .serviceArea(options: ServiceArea.allCases),
                condition: StepCondition(transportModes: [.car])
            ),
            OnboardingStep(id: OnboardingStepID("hours"), kind: .weeklyHours)
        ])))
    }

    /// Goes through the whole flow with the given transport and returns the IDs of the steps in the order they were shown.
    private func finish(_ flow: inout OnboardingFlow, transportMode: TransportMode) -> [String] {
        var visited = [flow.currentStep.id.rawValue]
        while let step = flow.advance(
            with: flow.currentStep.id == OnboardingStepID("transport") ? .transportMode(transportMode) : .acknowledged
        ) {
            visited.append(step.id.rawValue)
        }
        return visited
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
}
