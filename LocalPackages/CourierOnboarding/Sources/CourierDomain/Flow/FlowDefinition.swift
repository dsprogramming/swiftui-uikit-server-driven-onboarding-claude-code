import Foundation

/// A flow the app can go through; it exists only when every rule of the contract holds.
public struct FlowDefinition: Equatable, Sendable {
    /// Names the content, so the answers can say which flow a person saw.
    public let revision: String
    public let language: String
    public let steps: [FlowStep]
    public let skipped: [SkippedStep]
    public let summary: SummaryContent

    /// Leaves out the optional steps the app cannot show, and stops at the first required one.
    public init(revision: String, language: String, drafts: [StepDraft]) throws(FlowError) {
        var steps: [FlowStep] = []
        var skipped: [SkippedStep] = []
        for draft in drafts {
            let reason: SkippedStep.Reason
            switch draft.step {
            case let .success(step):
                guard let problem = step.problem(after: steps, skipped: skipped) else {
                    steps.append(step)
                    continue
                }
                reason = problem
            case let .failure(problem):
                reason = problem
            }
            guard !draft.isRequired else { throw .updateRequired(step: draft.id, reason: reason) }
            if let id = draft.id { skipped.append(SkippedStep(id: id, reason: reason)) }
        }

        let summaries = steps.filter { if case .summary = $0.content { true } else { false } }
        guard summaries.count == 1, let last = steps.last, last.conditions.isEmpty,
              case let .summary(summary) = last.content else { throw .invalidStructure }

        self.revision = revision
        self.language = language
        self.steps = steps
        self.skipped = skipped
        self.summary = summary
    }

    /// The steps a person with these answers goes through, in order.
    ///
    /// It is the only place that decides what comes next.
    /// Only answers of steps on the path count, so an answer left behind by an earlier choice cannot open a step.
    public func path(for answers: FlowAnswers) -> [FlowStep] {
        var path: [FlowStep] = []
        var counted: FlowAnswers = [:]
        for step in steps where step.conditions.allSatisfy({ $0.isTrue(for: counted) }) {
            path.append(step)
            counted[step.id] = answers[step.id]
        }
        return path
    }

    /// The number on the summary, rounded down once, or nothing when the flow has no estimate or an answer is missing.
    public func estimate(for answers: FlowAnswers) -> Int? {
        guard let estimate = summary.estimate else { return nil }
        let path = Set(path(for: answers).map(\.id))
        var product = estimate.base
        for factor in estimate.factors where path.contains(factor.step) {
            guard let value = factor.value(for: answers[factor.step]) else { return nil }
            product *= value
        }
        var whole = Decimal()
        NSDecimalRound(&whole, &product, 0, .down)
        return NSDecimalNumber(decimal: whole).intValue
    }
}
