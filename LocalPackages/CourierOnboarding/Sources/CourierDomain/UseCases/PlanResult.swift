/// What became of a plan after Send plan.
public enum PlanResult: Equatable, Sendable {
    case accepted
    /// One answer is wrong, and only the person can correct it.
    case rejected(step: OnboardingStepID)
    /// The plan was made with a flow that is no longer the current one.
    case flowOutOfDate
    /// The plan did not arrive, and the same plan can be sent again.
    case failed
}
