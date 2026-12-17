@testable import CourierData
import CourierDomain
import Foundation
import Testing

@Suite("Environment resource override")
struct EnvironmentOverrideTests {
    @Test("Each section has its own variable", arguments: [
        (OnboardingResource.flow, "ROUTEREADY_RESOURCE_FLOW"),
        (OnboardingResource.config, "ROUTEREADY_RESOURCE_CONFIG")
    ])
    func namesOneVariablePerSection(resource: OnboardingResource, key: String) {
        #expect(EnvironmentOverrideResourceLoader.environmentKey(for: resource) == key)
    }

    @Test("A section absent from the environment still comes from the bundle")
    func fallsThroughWithoutAnOverride() async throws {
        let loader = EnvironmentOverrideResourceLoader(environment: [:], fallback: BundledOnboardingResourceLoader())

        let overridden = try await loader.load(.flow)
        let bundled = try await BundledOnboardingResourceLoader().load(.flow)

        #expect(overridden == bundled)
    }

    @Test("An overridden flow reaches the courier in its own order")
    func reordersTheFlow() async {
        let loader = EnvironmentOverrideResourceLoader(
            environment: [EnvironmentOverrideResourceLoader.environmentKey(for: .flow): Self.areaFirstFlow],
            fallback: BundledOnboardingResourceLoader()
        )

        let definition = await OnboardingDefinitionRepository(source: loader).definition()

        #expect(definition.flow.steps.map(\.id.rawValue) == ["welcome", "area", "transport", "equipment", "availability", "plan"])
    }

    @Test("A malformed override falls back to the built-in definition rather than bypassing validation")
    func malformedOverrideFallsBack() async {
        let loader = EnvironmentOverrideResourceLoader(
            environment: [EnvironmentOverrideResourceLoader.environmentKey(for: .config): "{ \"version\": 1 }"],
            fallback: BundledOnboardingResourceLoader()
        )

        let definition = await OnboardingDefinitionRepository(source: loader).definition()

        #expect(definition == BuiltInDefinition.value)
    }

    private static let areaFirstFlow = """
    {
      "version": 1,
      "steps": [
        { "id": "welcome", "type": "welcome" },
        { "id": "area", "type": "service_area", "options": ["city_center", "residential", "mixed"] },
        { "id": "transport", "type": "transport_mode", "options": ["bicycle", "scooter", "car"] },
        { "id": "equipment", "type": "equipment_readiness" },
        { "id": "availability", "type": "weekly_hours" },
        { "id": "plan", "type": "capacity_summary" }
      ]
    }
    """
}
