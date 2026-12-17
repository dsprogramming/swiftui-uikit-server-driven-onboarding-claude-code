import AppComposition
import CourierData
import Testing

@Suite("Application composition")
struct AppCompositionTests {
    @Test("The real bundled graph loads a complete onboarding definition")
    func loadsDefinition() async {
        let definition = await AppComposition(environment: [:]).makeLoadOnboarding()()

        #expect(definition.flow.steps.count == 6)
        #expect(definition.flow.steps.map(\.id.rawValue) == ["welcome", "transport", "equipment", "area", "availability", "plan"])
    }

    @Test("A debug build lets automation replace a configuration section through the environment")
    func honorsAnEnvironmentOverrideInDebug() async {
        let key = EnvironmentOverrideResourceLoader.environmentKey(for: .config)
        let composition = AppComposition(environment: [key: Self.narrowHoursConfig])

        let definition = await composition.makeLoadOnboarding()()

        #if DEBUG
        #expect(definition.config.weeklyHoursBounds.maximum == 10)
        #else
        #expect(definition.config.weeklyHoursBounds.maximum == 60)
        #endif
    }

    private static let narrowHoursConfig = """
    {
      "version": 1,
      "weeklyHours": { "minimum": 5, "maximum": 10 },
      "equipmentRequirements": {
        "bicycle": ["insulated_delivery_bag"],
        "scooter": ["insulated_delivery_bag"],
        "car": ["insulated_delivery_bag"]
      },
      "capacity": {
        "baseStopsPerHour": 2,
        "transportMultipliers": { "bicycle": 1, "scooter": 1, "car": 1 },
        "areaMultipliers": { "city_center": 1, "residential": 1, "mixed": 1 }
      }
    }
    """
}
