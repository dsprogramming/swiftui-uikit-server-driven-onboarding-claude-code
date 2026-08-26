public struct CapacityInput: Equatable, Sendable {
    public let transportMode: TransportMode
    public let serviceArea: ServiceArea
    public let weeklyHours: WeeklyHours

    public init(transportMode: TransportMode, serviceArea: ServiceArea, weeklyHours: WeeklyHours) {
        self.transportMode = transportMode
        self.serviceArea = serviceArea
        self.weeklyHours = weeklyHours
    }

    public init?(_ session: OnboardingSession) {
        guard let transportMode = session.transportMode,
              let serviceArea = session.serviceArea,
              let weeklyHours = session.weeklyHours else { return nil }
        self.init(transportMode: transportMode, serviceArea: serviceArea, weeklyHours: weeklyHours)
    }
}
