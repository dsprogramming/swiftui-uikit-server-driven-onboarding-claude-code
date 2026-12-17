public struct OnboardingFlow: Sendable {
    public let steps: [OnboardingStep]
    public private(set) var cursor = 0
    public private(set) var session = OnboardingSession()

    public var currentStep: OnboardingStep { steps[cursor] }

    public init(_ flow: ValidatedFlow) {
        steps = flow.steps
    }

    public mutating func advance(with output: StepOutput) -> OnboardingStep? {
        session.apply(output)
        guard cursor + 1 < steps.count else { return nil }
        cursor += 1
        return steps[cursor]
    }

    public mutating func rewind(to index: Int) {
        cursor = min(max(0, index), steps.count - 1)
    }

    /// Returns to the first step with no answers, for a courier who finished one plan and starts another.
    ///
    /// Unlike `rewind(to:)`, which keeps every answer so an earlier step can be revisited, this discards the session.
    public mutating func restart() {
        cursor = 0
        session = OnboardingSession()
    }
}
