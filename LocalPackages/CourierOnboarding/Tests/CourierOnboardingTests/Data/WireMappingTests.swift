@testable import CourierData
import CourierDomain
import Foundation
import Testing

@Suite("Wire identifier mapping")
struct WireMappingTests {
    @Test("Two wire identifiers that collapse onto one domain key are rejected instead of trapping")
    func rejectsAmbiguousIdentifiers() {
        // An added alias such as "bike" next to "bicycle" used to trap inside Dictionary(uniqueKeysWithValues:).
        let entries = ["bicycle": Decimal(0.85), "bike": Decimal(1.15)]

        #expect(throws: DataValidationError.ambiguousIdentifier("bike")) {
            try entries.mappedToDomainKeys(key: { _ in TransportMode.bicycle }, value: { $0 })
        }
    }

    @Test("An unrecognized map key is dropped so completeness stays a domain decision")
    func dropsUnrecognizedIdentifiers() throws {
        let entries = ["bicycle": Decimal(0.85), "hovercraft": Decimal(3)]

        let mapped = try entries.mappedToDomainKeys(key: TransportMode.init(serverID:), value: { $0 })

        #expect(mapped == [.bicycle: 0.85])
    }

    @Test("A configuration that a mapper rejects falls back to the built-in definition")
    func fallsBackWhenMappingFails() async {
        let repository = OnboardingDefinitionRepository(source: StaticResourceSource(config: Self.configMissingCarEquipment))

        let definition = await repository.definition()

        #expect(definition == BuiltInDefinition.value)
    }

    @Test("A misspelled equipment identifier fails mapping instead of shortening the required list")
    func rejectsUnknownEquipmentIdentifier() throws {
        let dto = try JSONDecoder().decode(ConfigDTO.self, from: Data(Self.configWithMisspelledHelmet.utf8))

        #expect(throws: DataValidationError.unknownEquipmentItem("protectiv_helmet")) {
            try ConfigMapper().map(dto)
        }
    }

    @Test("A misspelled equipment identifier falls back to the built-in definition")
    func fallsBackForUnknownEquipmentIdentifier() async {
        let repository = OnboardingDefinitionRepository(source: StaticResourceSource(config: Self.configWithMisspelledHelmet))

        let definition = await repository.definition()

        #expect(definition == BuiltInDefinition.value)
    }

    private static let configWithMisspelledHelmet = """
    {
      "version": 1,
      "weeklyHours": { "minimum": 5, "maximum": 60 },
      "equipmentRequirements": {
        "bicycle": ["insulated_delivery_bag", "protectiv_helmet"],
        "scooter": ["insulated_delivery_bag", "protective_helmet"],
        "car": ["insulated_delivery_bag", "vehicle_documents"]
      },
      "capacity": {
        "baseStopsPerHour": 2.4,
        "transportMultipliers": { "bicycle": 0.85, "scooter": 1.05, "car": 1.15 },
        "areaMultipliers": { "city_center": 1.2, "residential": 0.9, "mixed": 1.0 }
      }
    }
    """

    private static let configMissingCarEquipment = """
    {
      "version": 1,
      "weeklyHours": { "minimum": 5, "maximum": 60 },
      "equipmentRequirements": {
        "bicycle": ["insulated_delivery_bag", "protective_helmet"],
        "scooter": ["insulated_delivery_bag", "protective_helmet"]
      },
      "capacity": {
        "baseStopsPerHour": 2.4,
        "transportMultipliers": { "bicycle": 0.85, "scooter": 1.05, "car": 1.15 },
        "areaMultipliers": { "city_center": 1.2, "residential": 0.9, "mixed": 1.0 }
      }
    }
    """
}
