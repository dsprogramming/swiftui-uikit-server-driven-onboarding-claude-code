import AppNavigation
import CourierData
import CourierDomain
import CourierUI
import Foundation

public struct AppComposition: Sendable {
    private let locale: Locale
    private let sourceDelay: Duration
    private let environment: [String: String]

    /// - Parameter environment: Read only in debug builds, where end-to-end automation uses it to replace the flow and the answers to a plan.
    ///   A release build ignores it, so no launch setting can change what a courier sees.
    public init(
        locale: Locale = .current,
        sourceDelay: Duration = .zero,
        environment: [String: String] = ProcessInfo.processInfo.environment
    ) {
        self.locale = locale
        self.sourceDelay = sourceDelay
        self.environment = environment
    }

    public func makeLoadOnboarding() -> LoadOnboardingUseCase {
        LoadOnboardingUseCase(provider: FlowRepository(source: makeFlowSource()))
    }

    public func makePlanSender() -> any PlanSending {
        let device = DevicePlanSender(appVersion: appVersion)
        #if DEBUG
        return EnvironmentPlanSender(environment: environment, fallback: device)
        #else
        return device
        #endif
    }

    /// The version of the app that made the plan, which the document of a plan names.
    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.0.0"
    }

    private func makeFlowSource() -> any FlowLoading {
        let bundled = BundledFlowLoader(delay: sourceDelay)
        #if DEBUG
        return EnvironmentFlowLoader(environment: environment, fallback: bundled)
        #else
        return bundled
        #endif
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
        onFinish: @escaping (FlowProgress) -> Void
    ) -> OnboardingCoordinator {
        OnboardingCoordinator(
            router: UIKitNavigationRouter(navigationController: navigationController),
            loadOnboarding: makeLoadOnboarding(),
            planSender: makePlanSender(),
            screens: OnboardingStepFactory(locale: locale),
            onFinish: onFinish
        )
    }
}
#endif
