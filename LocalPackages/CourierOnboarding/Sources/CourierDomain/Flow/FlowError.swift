/// Why the app cannot use a flow.
public enum FlowError: Error, Equatable, Sendable {
    case unsupportedVersion
    case malformed
    case duplicateID
    case invalidStructure
    /// A required step cannot be shown, so the person has to update the app; a step without a valid ID has no name.
    case updateRequired(step: OnboardingStepID?, reason: SkippedStep.Reason)
}
