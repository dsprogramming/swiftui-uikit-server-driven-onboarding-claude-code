public protocol OnboardingDefinitionProviding: Sendable {
    func definition() async -> OnboardingDefinition
}
