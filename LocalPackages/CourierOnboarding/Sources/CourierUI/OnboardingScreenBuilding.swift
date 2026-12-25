import AppNavigation
import CourierDomain

/// What the screen of a step can tell its coordinator.
public struct StepActions {
    /// The step is done; one that asks nothing has no answer.
    public let finish: (StepAnswer?) -> Void
    public let navigate: (OnboardingNavigationRequest) -> Void

    public init(finish: @escaping (StepAnswer?) -> Void, navigate: @escaping (OnboardingNavigationRequest) -> Void) {
        self.finish = finish
        self.navigate = navigate
    }
}

/// Builds every screen the coordinator shows, so the order of the screens is tested without SwiftUI.
@MainActor
public protocol OnboardingScreenBuilding {
    func makeLoadingScreen() -> NavigationScreen

    /// The screen of the current step.
    ///
    /// - Parameter status: Changes while the screen is there, so the screen has to observe it.
    func makeStepScreen(_ progress: FlowProgress, status: StepStatus, actions: StepActions) -> NavigationScreen

    func makeCompletionScreen(_ progress: FlowProgress, onPlanAgain: @escaping () -> Void) -> NavigationScreen

    func makeUpdateScreen(onTryAgain: @escaping () -> Void) -> NavigationScreen
}
