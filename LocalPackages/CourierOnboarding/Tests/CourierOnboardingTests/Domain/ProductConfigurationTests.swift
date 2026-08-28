@testable import CourierDomain
import Foundation
import Testing

/// Backs the INV-10 rules that `check-invariants.sh` can only assert as source text.
/// The guard notices a deleted rule; these tests notice a rule that stops working.
@Suite("Product configuration values")
struct ProductConfigurationTests {
    @Test("Equipment requirements must cover every transport mode")
    func rejectsMissingTransportMode() {
        let value = EquipmentConfiguration(requirements: [
            .bicycle: [.insulatedDeliveryBag, .protectiveHelmet],
            .scooter: [.insulatedDeliveryBag, .protectiveHelmet]
        ])

        #expect(value == nil)
    }

    @Test("A transport mode with no required equipment is rejected")
    func rejectsEmptyRequirementList() {
        let value = EquipmentConfiguration(requirements: [
            .bicycle: [.insulatedDeliveryBag, .protectiveHelmet],
            .scooter: [.insulatedDeliveryBag, .protectiveHelmet],
            .car: []
        ])

        #expect(value == nil)
    }

    @Test("A repeated equipment item is rejected so a courier cannot confirm the same requirement twice")
    func rejectsDuplicateRequirement() {
        let value = EquipmentConfiguration(requirements: [
            .bicycle: [.insulatedDeliveryBag, .insulatedDeliveryBag],
            .scooter: [.insulatedDeliveryBag, .protectiveHelmet],
            .car: [.insulatedDeliveryBag, .vehicleDocuments]
        ])

        #expect(value == nil)
    }

    @Test("Capacity multipliers must cover every service area")
    func rejectsMissingServiceArea() {
        let value = CapacityConfiguration(
            baseStopsPerHour: 2,
            transportMultipliers: [.bicycle: 1, .scooter: 1, .car: 1],
            areaMultipliers: [.cityCenter: 1, .residential: 1]
        )

        #expect(value == nil)
    }

    @Test("Weekly-hours bounds reject a non-positive minimum", arguments: [Decimal(0), Decimal(-5)])
    func rejectsNonPositiveMinimum(minimum: Decimal) {
        #expect(WeeklyHoursBounds(minimum: minimum, maximum: 60) == nil)
    }

    @Test("Weekly-hours bounds reject an inverted range")
    func rejectsInvertedRange() {
        #expect(WeeklyHoursBounds(minimum: 60, maximum: 5) == nil)
    }
}
