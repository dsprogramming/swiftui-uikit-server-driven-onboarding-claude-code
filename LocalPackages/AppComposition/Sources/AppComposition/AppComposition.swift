import AppNavigation
import CourierData
import CourierDomain
import CourierUI
import Foundation

public struct AppComposition: Sendable {
    private let locale: Locale
    private let sourceDelay: Duration

    public init(locale: Locale = .current, sourceDelay: Duration = .zero) {
        self.locale = locale
        self.sourceDelay = sourceDelay
    }

    public func makeDependencies() -> OnboardingDependencies {
        OnboardingDependencies(locale: locale)
    }

    public func makeLoadOnboarding() -> LoadOnboardingUseCase {
        LoadOnboardingUseCase(
            provider: OnboardingDefinitionRepository(
                source: BundledOnboardingResourceLoader(delay: sourceDelay)
            )
        )
    }

    @MainActor
    public func makeOnboardingCoordinator(
        router: any NavigationRouter,
        makeLoadingScreen: @escaping OnboardingLoadingScreenBuilder,
        makeScreen: @escaping OnboardingScreenBuilder,
        onFinish: @escaping (OnboardingSession) -> Void
    ) -> OnboardingCoordinator {
        OnboardingCoordinator(
            router: router,
            loadOnboarding: makeLoadOnboarding(),
            makeLoadingScreen: makeLoadingScreen,
            makeScreen: makeScreen,
            onFinish: onFinish
        )
    }
}

#if canImport(UIKit)
import UIKit

public extension AppComposition {
    @MainActor
    func makeRootCoordinator(window: UIWindow) -> RootCoordinator {
        RootCoordinator(window: window, composition: self)
    }

    @MainActor
    func makeOnboardingCoordinator(
        navigationController: UINavigationController,
        onFinish: @escaping (OnboardingSession) -> Void
    ) -> OnboardingCoordinator {
        let factory = OnboardingStepFactory(dependencies: makeDependencies())
        return makeOnboardingCoordinator(
            router: UIKitNavigationRouter(navigationController: navigationController),
            makeLoadingScreen: factory.makeLoadingScreen,
            makeScreen: factory.makeScreen,
            onFinish: onFinish
        )
    }
}
#endif
