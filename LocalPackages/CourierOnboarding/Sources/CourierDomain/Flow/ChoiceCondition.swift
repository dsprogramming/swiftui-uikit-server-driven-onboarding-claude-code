/// One line of a condition: it is true when an earlier choice of one has one of the named options.
public struct ChoiceCondition: Equatable, Sendable {
    public let step: OnboardingStepID
    public let options: Set<OptionID>

    public init(step: OnboardingStepID, isOneOf options: Set<OptionID>) {
        self.step = step
        self.options = options
    }

    func isTrue(for answers: FlowAnswers) -> Bool {
        guard case let .option(selected) = answers[step] else { return false }
        return options.contains(selected)
    }
}
