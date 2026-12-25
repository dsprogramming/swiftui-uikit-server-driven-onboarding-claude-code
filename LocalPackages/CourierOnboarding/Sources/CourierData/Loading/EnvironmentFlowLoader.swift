import Foundation

/// Serves a flow from the process environment when one is supplied there, and from `fallback` otherwise.
///
/// It exists for end-to-end automation, which cannot reach into the app process to swap a resource and can only launch it with an environment.
/// The text passes through the same reader as every other flow, so an override can only exercise the rules and never bypass them.
/// The composition root installs it in debug builds only.
public struct EnvironmentFlowLoader: FlowLoading {
    /// The variable that carries the flow, shared by the app and the automation that launches it.
    public static let environmentKey = "ROUTEREADY_RESOURCE_FLOW"

    private let environment: [String: String]
    private let fallback: any FlowLoading

    public init(environment: [String: String], fallback: any FlowLoading) {
        self.environment = environment
        self.fallback = fallback
    }

    public func load() async throws -> Data {
        guard let text = environment[Self.environmentKey] else { return try await fallback.load() }
        return Data(text.utf8)
    }
}
