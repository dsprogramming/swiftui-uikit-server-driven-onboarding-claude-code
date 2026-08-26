public struct OnboardingDefinition: Equatable, Sendable {
    public let flow: ValidatedFlow
    public let config: OnboardingConfig

    public init(flow: ValidatedFlow, config: OnboardingConfig) {
        self.flow = flow
        self.config = config
    }
}
