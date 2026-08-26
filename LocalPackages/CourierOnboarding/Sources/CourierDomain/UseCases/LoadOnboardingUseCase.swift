public struct LoadOnboardingUseCase: Sendable {
    private let provider: any OnboardingDefinitionProviding

    public init(provider: any OnboardingDefinitionProviding) {
        self.provider = provider
    }

    public func callAsFunction() async -> OnboardingDefinition {
        await provider.definition()
    }
}
