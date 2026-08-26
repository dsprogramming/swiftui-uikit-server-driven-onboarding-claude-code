import CourierDomain
import Foundation
import os

public struct OnboardingDefinitionRepository: OnboardingDefinitionProviding {
    private static let logger = Logger(subsystem: "io.routeready.mobile", category: "configuration")

    private let source: any OnboardingResourceLoading

    public init(source: any OnboardingResourceLoading) {
        self.source = source
    }

    public func definition() async -> OnboardingDefinition {
        do {
            async let flowData = source.load(.flow)
            async let configData = source.load(.config)
            let decoder = JSONDecoder()
            let flowDTO = try decoder.decode(FlowDTO.self, from: await flowData)
            let configDTO = try decoder.decode(ConfigDTO.self, from: await configData)
            let mapped = try FlowMapper().map(flowDTO)
            let flow = try OnboardingFlowValidator().validate(mapped.steps).prependingWarnings(mapped.warnings)
            return OnboardingDefinition(flow: flow, config: try ConfigMapper().map(configDTO))
        } catch {
            if !(error is CancellationError), !Task.isCancelled {
                Self.logger.error("Using the built-in onboarding configuration: \(String(describing: error), privacy: .public)")
            }
            return BuiltInDefinition.value
        }
    }
}
