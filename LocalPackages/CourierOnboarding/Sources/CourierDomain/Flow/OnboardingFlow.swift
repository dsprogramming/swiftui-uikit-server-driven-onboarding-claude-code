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
}
