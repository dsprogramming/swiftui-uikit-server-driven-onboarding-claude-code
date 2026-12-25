public struct OnboardingStep: Equatable, Sendable {
    public let id: OnboardingStepID
    public let kind: Kind
    public let condition: StepCondition?

    public init(id: OnboardingStepID, kind: Kind, condition: StepCondition? = nil) {
        self.id = id
        self.kind = kind
        self.condition = condition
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
