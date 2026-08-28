@testable import CourierDomain
import Foundation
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

    @Test(
        "A fractional estimate is truncated downward exactly once",
        arguments: [
            // 20 x 2.4 x 1.2 x 0.85 = 48.96, so rounding to nearest would report one stop too many.
            CapacityCase(weeklyHours: 20, baseStopsPerHour: 2.4, transport: 1.2, area: 0.85, expectedStops: 48),
            // 10 x 2.5 x 0.85 x 1 = 21.25 truncates below the halfway point.
            CapacityCase(weeklyHours: 10, baseStopsPerHour: 2.5, transport: 0.85, area: 1, expectedStops: 21),
            // 10 x 2.35 = 23.5, which would become 46 rather than 47 if any intermediate step rounded down.
            CapacityCase(weeklyHours: 10, baseStopsPerHour: 2.35, transport: 2, area: 1, expectedStops: 47)
        ]
    )
    func truncatesFractionalEstimate(testCase: CapacityCase) throws {
        let bounds = try #require(WeeklyHoursBounds(minimum: 5, maximum: 60))
        let hours = try #require(WeeklyHours(value: testCase.weeklyHours, bounds: bounds))
        let capacity = try #require(CapacityConfiguration(
            baseStopsPerHour: testCase.baseStopsPerHour,
            transportMultipliers: [.bicycle: 1, .scooter: 1, .car: testCase.transport],
            areaMultipliers: [.cityCenter: testCase.area, .residential: 1, .mixed: 1]
        ))
        let config = OnboardingConfig(
            weeklyHoursBounds: bounds,
            equipment: try makeEquipmentConfiguration(),
            capacity: capacity
        )
        let input = CapacityInput(transportMode: .car, serviceArea: .cityCenter, weeklyHours: hours)

        let result = CalculateDeliveryCapacityUseCase()(input, config: config)

        #expect(result.estimatedStops == testCase.expectedStops)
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

    struct CapacityCase: Sendable {
        let weeklyHours: Decimal
        let baseStopsPerHour: Decimal
        let transport: Decimal
        let area: Decimal
        let expectedStops: Int
    }

    private func makeEquipmentConfiguration() throws -> EquipmentConfiguration {
        try #require(EquipmentConfiguration(requirements: [
            .bicycle: [.insulatedDeliveryBag, .phoneMount],
            .scooter: [.insulatedDeliveryBag, .protectiveHelmet],
            .car: [.insulatedDeliveryBag, .vehicleDocuments]
        ]))
    }
}
