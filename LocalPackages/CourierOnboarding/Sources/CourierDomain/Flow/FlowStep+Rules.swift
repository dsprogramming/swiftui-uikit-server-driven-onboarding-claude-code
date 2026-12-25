extension FlowStep {
    /// The steps this one refers to, in its condition or in its estimate.
    private var dependencies: [OnboardingStepID] {
        conditions.map(\.step) + factors.map(\.step)
    }

    private var factors: [Estimate.Factor] {
        guard case let .summary(summary) = content else { return [] }
        return summary.estimate?.factors ?? []
    }

    /// Why the app cannot show the step after the given ones, or nothing when it can.
    func problem(after earlier: [FlowStep], skipped: [SkippedStep]) -> SkippedStep.Reason? {
        if dependencies.contains(where: { id in skipped.contains { $0.id == id } }) { return .dependencySkipped }
        return conditions.allSatisfy { Self.isValid($0, after: earlier) } && isContentValid(after: earlier) ? nil : .malformed
    }

    private static func isValid(_ condition: ChoiceCondition, after earlier: [FlowStep]) -> Bool {
        guard case let .singleChoice(choice) = earlier.first(where: { $0.id == condition.step })?.content else { return false }
        return !condition.options.isEmpty && condition.options.isSubset(of: choice.options.map(\.id))
    }

    private func isContentValid(after earlier: [FlowStep]) -> Bool {
        switch content {
        case .info:
            true
        case let .singleChoice(choice):
            Self.areUnique(choice.options)
        case let .multiChoice(choice):
            // The button leads back to the choice in the first condition, so without one it would lead nowhere.
            Self.areUnique(choice.options)
                && choice.minimumSelected <= choice.options.count
                && (choice.changeButton == nil || !conditions.isEmpty)
        case let .input(input):
            input.minimum <= input.maximum
        case .summary:
            factors.allSatisfy { Self.isUsable($0, after: earlier) }
        }
    }

    private static func areUnique(_ options: [ChoiceOption]) -> Bool {
        Set(options.map(\.id)).count == options.count
    }

    /// A number has to be there for everybody; a choice off the path leaves the estimate as it is.
    private static func isUsable(_ factor: Estimate.Factor, after earlier: [FlowStep]) -> Bool {
        guard let source = earlier.first(where: { $0.id == factor.step }) else { return false }
        switch source.content {
        case .input:
            return factor.multipliers == nil && source.conditions.isEmpty
        case let .singleChoice(choice):
            guard let multipliers = factor.multipliers else { return false }
            return choice.options.allSatisfy { multipliers[$0.id] != nil }
        case .info, .multiChoice, .summary:
            return false
        }
    }
}
