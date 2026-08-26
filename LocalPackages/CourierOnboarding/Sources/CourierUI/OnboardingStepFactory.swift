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
        onFinish: @escaping (StepOutput) -> Void
    ) -> NavigationScreen {
        switch step.kind {
        case .welcome:
            return host(WelcomeView { onFinish(.acknowledged) })
        case let .transportMode(options):
            let model = ChoiceViewModel(options: options, selected: session.transportMode) {
                onFinish(.transportMode($0))
            }
            return host(ChoiceView(
                title: "Choose your transport",
                subtitle: "Select the option you expect to use for most deliveries.",
                viewModel: model,
                label: { $0.title }
            ))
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
            return host(EquipmentReadinessView(viewModel: model))
        case let .serviceArea(options):
            let model = ChoiceViewModel(options: options, selected: session.serviceArea) {
                onFinish(.serviceArea($0))
            }
            return host(ChoiceView(
                title: "Choose a service area",
                subtitle: "Pick the environment where you would prefer to receive delivery offers.",
                viewModel: model,
                label: { $0.title }
            ))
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
                estimate: estimate
            ) {
                onFinish(.acknowledged)
            })
        }
    }

    private func host(_ view: some View) -> NavigationScreen {
        UIHostingController(rootView: view)
    }
}
#endif
