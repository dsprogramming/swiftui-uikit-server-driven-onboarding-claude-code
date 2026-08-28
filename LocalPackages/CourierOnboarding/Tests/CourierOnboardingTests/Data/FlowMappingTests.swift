@testable import CourierData
import CourierDomain
import Foundation
import Testing

@Suite("Flow mapping")
struct FlowMappingTests {
    @Test("An unrecognized step type is dropped and reported as a warning")
    func warnsAboutUnrecognizedStepType() throws {
        let mapped = try FlowMapper().map(try Self.decoded(Self.flowWithUnknownStep))

        #expect(mapped.steps.map(\.id) == [OnboardingStepID("welcome")])
        #expect(mapped.warnings == [.droppedUnknownStep(id: OnboardingStepID("survey"), type: "background_check")])
    }

    @Test("A selection step whose options are all unrecognized is dropped and reported")
    func dropsStepWithoutRecognizedOptions() throws {
        let mapped = try FlowMapper().map(try Self.decoded(Self.flowWithUnknownOptions))

        #expect(mapped.steps.isEmpty)
        #expect(mapped.warnings == [.droppedUnknownStep(id: OnboardingStepID("transport"), type: "transport_mode")])
    }

    @Test("A selection step keeps its recognized options and stays silent about the rest")
    func keepsRecognizedOptionSubset() throws {
        let mapped = try FlowMapper().map(try Self.decoded(Self.flowWithPartiallyKnownOptions))

        #expect(mapped.steps.map(\.kind) == [.transportMode(options: [.bicycle, .car])])
        #expect(mapped.warnings.isEmpty)
    }

    @Test("A flow declaring an unsupported contract version is rejected")
    func rejectsUnsupportedVersion() throws {
        let dto = try Self.decoded(Self.flowWithUnsupportedVersion)

        #expect(throws: DataValidationError.unsupportedVersion(2)) {
            try FlowMapper().map(dto)
        }
    }

    @Test("An unsupported flow version replaces the configuration section too")
    func fallsBackAtomicallyForUnsupportedVersion() async {
        let repository = OnboardingDefinitionRepository(source: StaticResourceSource(flow: Self.flowWithUnsupportedVersion))

        let definition = await repository.definition()

        #expect(definition == BuiltInDefinition.value)
    }

    private static func decoded(_ json: String) throws -> FlowDTO {
        try JSONDecoder().decode(FlowDTO.self, from: Data(json.utf8))
    }

    private static let flowWithUnknownStep = """
    {
      "version": 1,
      "steps": [
        { "id": "welcome", "type": "welcome" },
        { "id": "survey", "type": "background_check" }
      ]
    }
    """

    private static let flowWithUnknownOptions = """
    {
      "version": 1,
      "steps": [
        { "id": "transport", "type": "transport_mode", "options": ["hovercraft", "tram"] }
      ]
    }
    """

    private static let flowWithPartiallyKnownOptions = """
    {
      "version": 1,
      "steps": [
        { "id": "transport", "type": "transport_mode", "options": ["bicycle", "hovercraft", "car"] }
      ]
    }
    """

    private static let flowWithUnsupportedVersion = """
    {
      "version": 2,
      "steps": [
        { "id": "welcome", "type": "welcome" }
      ]
    }
    """
}
