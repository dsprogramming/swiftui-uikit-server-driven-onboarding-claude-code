public struct LoadOnboardingUseCase: Sendable {
    private let provider: any FlowProviding

    public init(provider: any FlowProviding) {
        self.provider = provider
    }

    public func callAsFunction() async -> LoadedFlow {
        await provider.flow()
    }
}
