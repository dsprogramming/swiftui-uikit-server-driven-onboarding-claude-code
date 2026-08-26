@testable import CourierDomain
import Testing

@Suite("Delivery capacity")
struct DeliveryCapacityTests {
    @Test("Capacity combines weekly availability with transport and area profiles")
    func calculatesCapacity() throws {
        let bounds = try #require(WeeklyHoursBounds(minimum: 5, maximum: 60))
        let hours = try #require(WeeklyHours(value: 20, bounds: bounds))
        let capacity = try #require(CapacityConfiguration(
            baseStopsPerHour: 2.5,
            transportMultipliers: [.bicycle: 0.8, .scooter: 1, .car: 1.2],
            areaMultipliers: [.cityCenter: 1.1, .residential: 0.9, .mixed: 1]
        ))
        let config = OnboardingConfig(
            weeklyHoursBounds: bounds,
            equipment: try makeEquipmentConfiguration(),
            capacity: capacity
        )
        let input = CapacityInput(transportMode: .car, serviceArea: .cityCenter, weeklyHours: hours)

        let result = CalculateDeliveryCapacityUseCase()(input, config: config)

        #expect(result.estimatedStops == 66)
    }

    @Test("A capacity configuration must cover every selectable option")
    func rejectsIncompleteConfiguration() {
        let value = CapacityConfiguration(
            baseStopsPerHour: 2,
            transportMultipliers: [.bicycle: 1],
            areaMultipliers: [.cityCenter: 1, .residential: 1, .mixed: 1]
        )

        #expect(value == nil)
    }

    private func makeEquipmentConfiguration() throws -> EquipmentConfiguration {
        try #require(EquipmentConfiguration(requirements: [
            .bicycle: [.insulatedDeliveryBag, .phoneMount],
            .scooter: [.insulatedDeliveryBag, .protectiveHelmet],
            .car: [.insulatedDeliveryBag, .vehicleDocuments]
        ]))
    }
}
