import CourierDomain
@testable import CourierUI
import Foundation
import Testing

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
