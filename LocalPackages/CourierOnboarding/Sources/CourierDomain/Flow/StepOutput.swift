public enum StepOutput: Hashable, Sendable {
    case transportMode(TransportMode)
    case equipmentReadiness(EquipmentReadiness)
    case serviceArea(ServiceArea)
    case weeklyHours(WeeklyHours)
    case acknowledged
}
