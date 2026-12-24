import AppNavigation
import CourierData
import CourierDomain
import CourierUI
import Foundation

public struct AppComposition: Sendable {
    private let locale: Locale
    private let sourceDelay: Duration
    private let environment: [String: String]

    /// - Parameter environment: Read only in debug builds, where end-to-end automation uses it to replace a
    ///   configuration section. A release build ignores it, so no launch setting can change what a courier sees.
    public init(
        locale: Locale = .current,
        sourceDelay: Duration = .zero,
        environment: [String: String] = ProcessInfo.processInfo.environment
    ) {
        self.locale = locale
        self.sourceDelay = sourceDelay
        self.environment = environment
    }

    public func makeDependencies() -> OnboardingDependencies {
        OnboardingDependencies(locale: locale)
    }

    public func makeLoadOnboarding() -> LoadOnboardingUseCase {
        LoadOnboardingUseCase(provider: OnboardingDefinitionRepository(source: makeResourceSource()))
    }

    private func makeResourceSource() -> any OnboardingResourceLoading {
        let bundled = BundledOnboardingResourceLoader(delay: sourceDelay)
        #if DEBUG
        return EnvironmentOverrideResourceLoader(environment: environment, fallback: bundled)
        #else
        return bundled
        #endif
    }

    @MainActor
    public func makeOnboardingCoordinator(
        router: any NavigationRouter,
        makeLoadingScreen: @escaping OnboardingLoadingScreenBuilder,
        makeScreen: @escaping OnboardingScreenBuilder,
        makeCompletionScreen: @escaping OnboardingCompletionScreenBuilder,
        onFinish: @escaping (OnboardingSession) -> Void
    ) -> OnboardingCoordinator {
        OnboardingCoordinator(
            router: router,
            loadOnboarding: makeLoadOnboarding(),
            makeLoadingScreen: makeLoadingScreen,
            makeScreen: makeScreen,
            makeCompletionScreen: makeCompletionScreen,
            onFinish: onFinish
        )
    }
}

#if canImport(UIKit)
import UIKit

public extension AppComposition {
    @MainActor
    func makeRootCoordinator(window: UIWindow) -> RootCoordinator {
        #if DEBUG
        if environment[AutomationEnvironment.animationsKey] == AutomationEnvironment.off {
            UIView.setAnimationsEnabled(false)
        }
        #endif
        return RootCoordinator(window: window, composition: self)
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
            makeCompletionScreen: factory.makeCompletionScreen,
            onFinish: onFinish
        )
    }
}
#endif
