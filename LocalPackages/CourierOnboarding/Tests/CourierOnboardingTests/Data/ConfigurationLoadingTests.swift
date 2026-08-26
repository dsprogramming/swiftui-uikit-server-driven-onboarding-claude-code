@testable import CourierData
import CourierDomain
import Foundation
import Testing

@Suite("Configuration loading")
struct ConfigurationLoadingTests {
    @Test("The bundled resources produce the courier planning flow")
    func loadsBundledDefinition() async {
        let repository = OnboardingDefinitionRepository(source: BundledOnboardingResourceLoader())

        let definition = await repository.definition()

        #expect(definition.flow.steps.count == 6)
        #expect(definition.flow.steps.first?.kind == .welcome)
        #expect(definition.flow.steps.last?.kind == .capacitySummary)
        #expect(definition.flow.warnings.isEmpty)
        #expect(definition.config.equipment.items(for: .bicycle).contains(.protectiveHelmet))
    }

    @Test("Unreadable configuration falls back atomically")
    func fallsBackForInvalidResources() async {
        let repository = OnboardingDefinitionRepository(source: InvalidSource())

        let definition = await repository.definition()

        #expect(definition == BuiltInDefinition.value)
    }
}

private struct InvalidSource: OnboardingResourceLoading {
    func load(_ resource: OnboardingResource) async throws -> Data {
        Data("not json".utf8)
    }
}
