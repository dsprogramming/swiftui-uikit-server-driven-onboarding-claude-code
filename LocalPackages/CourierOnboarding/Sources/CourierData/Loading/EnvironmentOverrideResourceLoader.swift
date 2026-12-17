import Foundation

/// Serves a resource section from the process environment when one is supplied there, and from `fallback` otherwise.
///
/// It exists for end-to-end automation, which cannot reach into the app process to swap a resource and can only
/// launch it with an environment. The text passes through the same decoding, mapping, validation, and atomic
/// fallback as a bundled file, so an override can only exercise the real pipeline and never bypass it.
/// The composition root installs it in debug builds only.
public struct EnvironmentOverrideResourceLoader: OnboardingResourceLoading {
    private let environment: [String: String]
    private let fallback: any OnboardingResourceLoading

    public init(environment: [String: String], fallback: any OnboardingResourceLoading) {
        self.environment = environment
        self.fallback = fallback
    }

    /// The variable that carries one section, shared by the app and the automation that launches it.
    public static func environmentKey(for resource: OnboardingResource) -> String {
        "ROUTEREADY_RESOURCE_\(resource.rawValue.uppercased())"
    }

    public func load(_ resource: OnboardingResource) async throws -> Data {
        guard let text = environment[Self.environmentKey(for: resource)] else {
            return try await fallback.load(resource)
        }
        return Data(text.utf8)
    }
}
