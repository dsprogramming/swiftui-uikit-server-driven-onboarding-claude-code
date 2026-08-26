import Foundation

public struct BundledOnboardingResourceLoader: OnboardingResourceLoading {
    private let delay: Duration

    public init(delay: Duration = .zero) {
        self.delay = delay
    }

    public func load(_ resource: OnboardingResource) async throws -> Data {
        if delay > .zero { try await Task.sleep(for: delay) }
        guard let url = Bundle.module.url(forResource: resource.rawValue, withExtension: "json") else {
            throw BundledResourceError.resourceMissing(resource)
        }
        return try Data(contentsOf: url)
    }
}
