public struct OnboardingStep: Equatable, Sendable {
    public let id: OnboardingStepID
    public let kind: Kind

    public init(id: OnboardingStepID, kind: Kind) {
        self.id = id
        self.kind = kind
    }

    public enum Kind: Equatable, Sendable {
        case welcome
        case transportMode(options: [TransportMode])
        case equipmentReadiness
        case serviceArea(options: [ServiceArea])
        case weeklyHours
        case capacitySummary
    }
}
