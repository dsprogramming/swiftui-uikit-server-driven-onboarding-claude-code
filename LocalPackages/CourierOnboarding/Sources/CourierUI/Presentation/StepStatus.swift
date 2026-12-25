import Observation

/// What became of the plan, as the screen of a step has to show it.
///
/// The coordinator changes it on a screen that already exists, which is why it is an object and not a value.
@MainActor
@Observable
public final class StepStatus {
    public enum Value: Equatable, Sendable {
        case normal
        case sending
        /// The plan did not arrive, and the same plan can be sent again.
        case notSent
        /// The answer to this step was not accepted.
        case rejected
        /// The flow changed after the plan was made, and this is where the new one goes on.
        case flowChanged
    }

    public internal(set) var value: Value

    init(_ value: Value = .normal) {
        self.value = value
    }

    /// A message about an answer is out of date as soon as the answer changes.
    func answerChanged() {
        value = .normal
    }
}
