@testable import CourierData
import Foundation

/// Serves caller-supplied resource text next to the bundled originals, so one malformed section stays the only variable under test.
struct StaticResourceSource: OnboardingResourceLoading {
    var flow: String?
    var config: String?

    func load(_ resource: OnboardingResource) async throws -> Data {
        let replacement: String? = switch resource {
        case .flow: flow
        case .config: config
        }
        guard let replacement else { return try await BundledOnboardingResourceLoader().load(resource) }
        return Data(replacement.utf8)
    }
}
