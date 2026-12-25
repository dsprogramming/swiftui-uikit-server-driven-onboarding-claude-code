/// Where a person is in a flow, and every answer given so far.
///
/// No answer is ever cleared: the path decides which of them are shown, sent, and used in the estimate.
public struct FlowProgress: Equatable, Sendable {
    public let flow: FlowDefinition
    public private(set) var answers: FlowAnswers = [:]
    /// How many steps Back can leave, which is also the index of the visible screen in the navigation stack.
    public private(set) var depth = 0

    public init(_ flow: FlowDefinition) {
        self.flow = flow
    }

    /// A condition only looks back, so an answer never moves the steps in front of the current one.
    public var currentStep: FlowStep { flow.path(for: answers)[depth] }

    public var currentAnswer: StepAnswer? { answers[currentStep.id] }

    /// The position of a step the person has already passed, or nothing when Back cannot reach it.
    public func depth(of step: OnboardingStepID) -> Int? {
        flow.path(for: answers).prefix(depth).firstIndex { $0.id == step }
    }

    /// Keeps the answer to the current step and moves to the next one, or returns nothing after the last.
    public mutating func advance(with answer: StepAnswer? = nil) -> FlowStep? {
        if let answer { answers[currentStep.id] = answer }
        let path = flow.path(for: answers)
        guard depth + 1 < path.count else { return nil }
        depth += 1
        return path[depth]
    }

    /// Returns to a step the person has already passed, by its position on the path, and keeps every answer.
    public mutating func rewind(to depth: Int) {
        self.depth = min(max(0, depth), self.depth)
    }

    /// Returns to the first step with no answers, for a person who finished one plan and starts another.
    public mutating func restart() {
        self = Self(flow)
    }
}
