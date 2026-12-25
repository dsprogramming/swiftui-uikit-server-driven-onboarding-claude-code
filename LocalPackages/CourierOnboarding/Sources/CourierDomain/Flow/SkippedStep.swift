/// An optional step the app left out, which is reported together with the answers.
public struct SkippedStep: Equatable, Sendable {
    public enum Reason: Error, Equatable, Sendable {
        /// The type of the step, or the format of its input, is newer than the app.
        case unsupported
        case malformed
        /// The step refers to one that was skipped itself.
        case dependencySkipped
    }

    public let id: OnboardingStepID
    public let reason: Reason

    public init(id: OnboardingStepID, reason: Reason) {
        self.id = id
        self.reason = reason
    }
}
