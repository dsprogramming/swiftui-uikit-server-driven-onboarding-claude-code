public struct OnboardingFlowValidator: Sendable {
    public init() {}

    public func validate(_ steps: [OnboardingStep]) throws(FlowValidationError) -> ValidatedFlow {
        guard !steps.isEmpty else { throw .emptyFlow }
        guard steps.count == StepKindID.allCases.count else {
            throw .unexpectedStepCount(expected: StepKindID.allCases.count, actual: steps.count)
        }

        var stepIDs: Set<OnboardingStepID> = []
        var kinds: Set<StepKindID> = []
        for step in steps {
            guard stepIDs.insert(step.id).inserted else { throw .duplicateStepID(step.id) }
            guard kinds.insert(step.kind.validationID).inserted else { throw .duplicateStepKind(stepID: step.id) }
        }

        guard steps.first?.kind.validationID == .welcome else { throw .welcomeMustBeFirst }
        guard steps.last?.kind.validationID == .capacitySummary else { throw .summaryMustBeLast }

        var available: Set<SessionKey> = []
        for step in steps {
            let missing = step.kind.requires.subtracting(available)
            guard missing.isEmpty else { throw .unsatisfiedRequirement(stepID: step.id, missing: missing) }
            // A conditional step may be skipped, so nothing later can count on its answer.
            if step.condition == nil { available.formUnion(step.kind.produces) }
        }
        return ValidatedFlow(steps: steps)
    }
}

private enum StepKindID: CaseIterable, Hashable {
    case welcome
    case transportMode
    case equipmentReadiness
    case serviceArea
    case weeklyHours
    case capacitySummary
}

private extension OnboardingStep.Kind {
    var validationID: StepKindID {
        switch self {
        case .welcome: .welcome
        case .transportMode: .transportMode
        case .equipmentReadiness: .equipmentReadiness
        case .serviceArea: .serviceArea
        case .weeklyHours: .weeklyHours
        case .capacitySummary: .capacitySummary
        }
    }
}
