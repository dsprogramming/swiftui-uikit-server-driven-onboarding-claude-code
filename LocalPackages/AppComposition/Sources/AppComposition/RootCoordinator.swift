#if canImport(UIKit)
import AppNavigation
import CourierUI
import os
import UIKit

@MainActor
public final class RootCoordinator: Coordinator {
    private static let logger = Logger(subsystem: "io.routeready.mobile", category: "lifecycle")

    private let window: UIWindow
    private let composition: AppComposition
    private let navigationController = UINavigationController()
    private var onboarding: OnboardingCoordinator?

    init(window: UIWindow, composition: AppComposition) {
        self.window = window
        self.composition = composition
    }

    public func start() {
        onboarding?.stop()
        navigationController.navigationBar.applyDesignSystem()
        window.rootViewController = navigationController
        let coordinator = composition.makeOnboardingCoordinator(
            navigationController: navigationController
        ) { _ in
            Self.logger.info("Courier setup completed")
        }
        onboarding = coordinator
        coordinator.start()
        window.makeKeyAndVisible()
    }

    public func stop() {
        onboarding?.stop()
        onboarding = nil
    }
}
#endif
