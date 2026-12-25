import Foundation

/// The answer to one step; a step that asks nothing has none.
public enum StepAnswer: Equatable, Sendable {
    case option(OptionID)
    case options(Set<OptionID>)
    case decimal(Decimal)
}

/// Answers are kept by step, so two steps of one type never overwrite each other.
public typealias FlowAnswers = [OnboardingStepID: StepAnswer]
