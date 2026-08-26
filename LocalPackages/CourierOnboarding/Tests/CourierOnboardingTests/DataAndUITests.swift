@testable import CourierData
import CourierDomain
@testable import CourierUI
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

@MainActor
@Suite("Onboarding view models")
struct ViewModelTests {
    @Test("A choice must be selected before continuing")
    func requiresAChoice() {
        var outputs: [TransportMode] = []
        let model = ChoiceViewModel(options: TransportMode.allCases, selected: nil) { outputs.append($0) }

        model.continueTapped()
        model.select(.scooter)
        model.continueTapped()

        #expect(outputs == [.scooter])
    }

    @Test("Invalid weekly hours stay on the screen as typed domain feedback")
    func reportsInvalidHours() {
        let model = WeeklyHoursViewModel(
            prefilled: nil,
            bounds: .standard,
            parser: WeeklyHoursParser(locale: Locale(identifier: "en_US")),
            onContinue: { _ in }
        )

        model.inputChanged("2")
        model.continueTapped()

        #expect(model.error == .outOfBounds(.standard))
    }

    @Test("Equipment readiness completes only after every requirement is confirmed")
    func requiresEveryEquipmentItem() throws {
        let configuration = try #require(EquipmentConfiguration(requirements: [
            .bicycle: [.insulatedDeliveryBag, .phoneMount],
            .scooter: [.insulatedDeliveryBag],
            .car: [.vehicleDocuments]
        ]))
        var outputs: [EquipmentReadiness] = []
        let model = EquipmentReadinessViewModel(
            transportMode: .bicycle,
            prefilled: nil,
            configuration: configuration
        ) { outputs.append($0) }

        model.toggle(.insulatedDeliveryBag)
        model.continueTapped()
        model.toggle(.phoneMount)
        model.continueTapped()

        #expect(outputs.count == 1)
        #expect(outputs.first?.transportMode == .bicycle)
        #expect(outputs.first?.confirmedItems == [.insulatedDeliveryBag, .phoneMount])
    }
}
