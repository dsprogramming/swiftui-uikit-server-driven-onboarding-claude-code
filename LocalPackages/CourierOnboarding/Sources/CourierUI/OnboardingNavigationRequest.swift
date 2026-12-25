import CourierDomain

/// Backward navigation a screen can ask for without knowing how the flow is presented.
/// Screens never call the router themselves; the coordinator owns every push and pop.
public enum OnboardingNavigationRequest: Equatable, Sendable {
    /// Return to an earlier step, however many screens are above it.
    case step(OnboardingStepID)

    /// Return to the first step, keeping every answer.
    case firstStep
}
