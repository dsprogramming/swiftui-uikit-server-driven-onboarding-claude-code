public struct OnboardingSession: Equatable, Sendable {
    public var transportMode: TransportMode?
    public var equipmentReadiness: EquipmentReadiness?
    public var serviceArea: ServiceArea?
    public var weeklyHours: WeeklyHours?

    public init() {}

    public mutating func apply(_ output: StepOutput) {
        switch output {
        case let .transportMode(value):
            if transportMode != value { equipmentReadiness = nil }
            transportMode = value
        case let .equipmentReadiness(value): equipmentReadiness = value
        case let .serviceArea(value): serviceArea = value
        case let .weeklyHours(value): weeklyHours = value
        case .acknowledged: break
        }
    }
}
