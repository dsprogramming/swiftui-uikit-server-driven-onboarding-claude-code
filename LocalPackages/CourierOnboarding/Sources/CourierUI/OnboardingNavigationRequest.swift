/// Backward navigation a screen can ask for without knowing how the flow is presented.
/// Screens never call the router themselves; the coordinator owns every push and pop.
public enum OnboardingNavigationRequest: Sendable {
    /// Return to the step before this one.
    case previousStep

    /// Return to the first step, discarding every step reached since.
    case firstStep
}
