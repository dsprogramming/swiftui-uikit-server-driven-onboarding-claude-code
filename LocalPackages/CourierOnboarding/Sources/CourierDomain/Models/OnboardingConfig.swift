public struct OnboardingConfig: Equatable, Sendable {
    public let weeklyHoursBounds: WeeklyHoursBounds
    public let equipment: EquipmentConfiguration
    public let capacity: CapacityConfiguration

    public init(
        weeklyHoursBounds: WeeklyHoursBounds,
        equipment: EquipmentConfiguration,
        capacity: CapacityConfiguration
    ) {
        self.weeklyHoursBounds = weeklyHoursBounds
        self.equipment = equipment
        self.capacity = capacity
    }
}
