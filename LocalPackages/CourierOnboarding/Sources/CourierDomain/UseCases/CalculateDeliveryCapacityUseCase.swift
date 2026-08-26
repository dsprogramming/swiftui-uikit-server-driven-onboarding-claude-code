import Foundation

public struct CalculateDeliveryCapacityUseCase: Sendable {
    public init() {}

    public func callAsFunction(_ input: CapacityInput, config: OnboardingConfig) -> DeliveryCapacity {
        let transport = config.capacity.transportMultipliers[input.transportMode] ?? 0
        let area = config.capacity.areaMultipliers[input.serviceArea] ?? 0
        var estimate = input.weeklyHours.value * config.capacity.baseStopsPerHour * transport * area
        var rounded = Decimal()
        NSDecimalRound(&rounded, &estimate, 0, .down)
        return DeliveryCapacity(estimatedStops: NSDecimalNumber(decimal: rounded).intValue)
    }
}
