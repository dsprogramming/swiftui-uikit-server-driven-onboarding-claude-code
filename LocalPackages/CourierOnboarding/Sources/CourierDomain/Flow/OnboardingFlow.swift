public struct OnboardingFlow: Sendable {
    public let steps: [OnboardingStep]
    public private(set) var session = OnboardingSession()

    /// Indices of the steps on the navigation stack, in the order the courier reached them.
    ///
    /// A step skipped by its condition is never on the path, so a position on the path is not an index in `steps`.
    private var path = [0]

    /// How many steps Back can leave, which is also the index of the visible screen in the navigation stack.
    public var depth: Int { path.count - 1 }

    public var currentStep: OnboardingStep { steps[path[depth]] }

    public init(_ flow: ValidatedFlow) {
        steps = flow.steps
    }

    public mutating func advance(with output: StepOutput) -> OnboardingStep? {
        session.apply(output)
        guard let next = nextIndex() else { return nil }
        path.append(next)
        return steps[next]
    }

    /// Returns to a step the courier has already passed, by its position on the path, and keeps every answer.
    public mutating func rewind(to depth: Int) {
        path.removeSubrange((min(max(0, depth), self.depth) + 1)...)
    }

    /// Returns to the first step with no answers, for a courier who finished one plan and starts another.
    ///
    /// Unlike `rewind(to:)`, which keeps every answer so an earlier step can be revisited, this discards the session.
    public mutating func restart() {
        path = [0]
        session = OnboardingSession()
    }

    /// The only place that decides what comes next.
    private func nextIndex() -> Int? {
        steps.indices.first { $0 > path[depth] && (steps[$0].condition?.isMet(by: session) ?? true) }
    }
}
