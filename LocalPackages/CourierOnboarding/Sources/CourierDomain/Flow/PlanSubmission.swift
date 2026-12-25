import Foundation

/// A finished plan on its way to the server.
public struct PlanSubmission: Equatable, Sendable {
    /// The server counts plans by it, so a retry has to repeat it.
    public let id: UUID
    public let flow: FlowDefinition

    /// Only the answers of steps on the path; one left behind by an earlier choice is not a part of the plan.
    public let answers: FlowAnswers

    public init(id: UUID, flow: FlowDefinition, answers: FlowAnswers) {
        let path = Set(flow.path(for: answers).map(\.id))
        self.id = id
        self.flow = flow
        self.answers = answers.filter { path.contains($0.key) }
    }

    /// Repeats the earlier submission when it carries the same plan, and makes a new one otherwise.
    public init(_ progress: FlowProgress, retrying earlier: PlanSubmission?) {
        let new = Self(id: UUID(), flow: progress.flow, answers: progress.answers)
        if let earlier, earlier.flow == new.flow, earlier.answers == new.answers {
            self = earlier
        } else {
            self = new
        }
    }
}
