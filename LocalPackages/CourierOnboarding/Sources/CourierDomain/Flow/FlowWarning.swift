public enum FlowWarning: Equatable, Sendable {
    case droppedUnknownStep(id: OnboardingStepID, type: String)
}
