#if canImport(UIKit)
import AppNavigation
import CourierDomain
import SwiftUI
import UIKit

@MainActor
public struct OnboardingStepFactory {
    private let dependencies: OnboardingDependencies

    public init(dependencies: OnboardingDependencies) {
        self.dependencies = dependencies
    }

    public func makeLoadingScreen() -> NavigationScreen {
        host(OnboardingLoadingView())
    }

    public func makeScreen(
        step: OnboardingStep,
        session: OnboardingSession,
        config: OnboardingConfig,
        onFinish: @escaping (StepOutput) -> Void,
        onNavigate: @escaping (OnboardingNavigationRequest) -> Void
    ) -> NavigationScreen {
        switch step.kind {
        case .welcome:
            return host(WelcomeView { onFinish(.acknowledged) })
        case let .transportMode(options):
            let model = ChoiceViewModel(options: options, selected: session.transportMode) {
                onFinish(.transportMode($0))
            }
            return host(TransportModeView(viewModel: model))
        case .equipmentReadiness:
            guard let transportMode = session.transportMode else {
                assertionFailure("Equipment readiness requires a selected transport mode")
                return host(EmptyView())
            }
            let model = EquipmentReadinessViewModel(
                transportMode: transportMode,
                prefilled: session.equipmentReadiness,
                configuration: config.equipment
            ) { onFinish(.equipmentReadiness($0)) }
            return host(EquipmentReadinessView(viewModel: model) { onNavigate(.previousStep) })
        case let .serviceArea(options):
            let model = ChoiceViewModel(options: options, selected: session.serviceArea) {
                onFinish(.serviceArea($0))
            }
            return host(ServiceAreaView(viewModel: model))
        case .weeklyHours:
            let model = WeeklyHoursViewModel(
                prefilled: session.weeklyHours,
                bounds: config.weeklyHoursBounds,
                parser: dependencies.hoursParser
            ) { onFinish(.weeklyHours($0)) }
            return host(WeeklyHoursView(viewModel: model))
        case .capacitySummary:
            guard let input = CapacityInput(session),
                  let equipmentReadiness = session.equipmentReadiness else {
                assertionFailure("A validated flow reached its summary without the required answers")
                return host(EmptyView())
            }
            let estimate = dependencies.calculateCapacity(input, config: config)
            return host(CapacitySummaryView(
                input: input,
                equipmentReadiness: equipmentReadiness,
                estimate: estimate,
                onFinish: { onFinish(.acknowledged) },
                onStartOver: { onNavigate(.firstStep) }
            ))
        }
    }

    public func makeCompletionScreen(
        session: OnboardingSession,
        config: OnboardingConfig,
        onPlanAgain: @escaping () -> Void
    ) -> NavigationScreen {
        guard let input = CapacityInput(session) else {
            assertionFailure("Onboarding completed without the answers the estimate needs")
            return host(EmptyView())
        }
        let estimate = dependencies.calculateCapacity(input, config: config)
        return host(SetupCompleteView(input: input, estimate: estimate, onPlanAgain: onPlanAgain))
    }

    private func host(_ view: some View) -> NavigationScreen {
        let screen = UIHostingController(rootView: view)
        // The design shows Back as an icon alone; the system still reads it as "Back".
        screen.navigationItem.backButtonDisplayMode = .minimal
        return screen
    }
}
#endif
