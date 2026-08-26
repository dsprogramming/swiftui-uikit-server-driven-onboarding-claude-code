public struct ValidatedFlow: Equatable, Sendable {
    public let steps: [OnboardingStep]
    public let warnings: [FlowWarning]

    init(steps: [OnboardingStep], warnings: [FlowWarning] = []) {
        self.steps = steps
        self.warnings = warnings
    }

    public func prependingWarnings(_ additional: [FlowWarning]) -> Self {
        Self(steps: steps, warnings: additional + warnings)
    }
}
