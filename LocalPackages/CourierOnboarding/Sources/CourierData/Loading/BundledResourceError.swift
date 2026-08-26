public enum BundledResourceError: Error, Equatable, Sendable {
    case resourceMissing(OnboardingResource)
}
