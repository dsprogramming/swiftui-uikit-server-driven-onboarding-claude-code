/// A step as it was read, before it is checked against the steps in front of it.
public struct StepDraft: Sendable {
    public let id: OnboardingStepID?
    /// Says what to do when the app cannot show the step, and nothing about whether a person may leave it out.
    public let isRequired: Bool
    public let step: Result<FlowStep, SkippedStep.Reason>

    public init(id: OnboardingStepID?, isRequired: Bool, step: Result<FlowStep, SkippedStep.Reason>) {
        self.id = id
        self.isRequired = isRequired
        self.step = step
    }
}
