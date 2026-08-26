public extension OnboardingStep.Kind {
    var produces: Set<SessionKey> {
        switch self {
        case .transportMode: [.transportMode]
        case .equipmentReadiness: [.equipmentReadiness]
        case .serviceArea: [.serviceArea]
        case .weeklyHours: [.weeklyHours]
        case .welcome, .capacitySummary: []
        }
    }

    var requires: Set<SessionKey> {
        switch self {
        case .equipmentReadiness: [.transportMode]
        case .capacitySummary: Set(SessionKey.allCases)
        case .welcome, .transportMode, .serviceArea, .weeklyHours: []
        }
    }
}
