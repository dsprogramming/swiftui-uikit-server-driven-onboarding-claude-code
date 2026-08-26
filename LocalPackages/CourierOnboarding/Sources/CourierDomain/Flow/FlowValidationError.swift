public enum FlowValidationError: Error, Equatable, Sendable {
    case emptyFlow
    case unexpectedStepCount(expected: Int, actual: Int)
    case duplicateStepID(OnboardingStepID)
    case duplicateStepKind(stepID: OnboardingStepID)
    case welcomeMustBeFirst
    case summaryMustBeLast
    case unsatisfiedRequirement(stepID: OnboardingStepID, missing: Set<SessionKey>)
}
