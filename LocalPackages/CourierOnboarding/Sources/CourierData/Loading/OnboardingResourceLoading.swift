import Foundation

public protocol OnboardingResourceLoading: Sendable {
    func load(_ resource: OnboardingResource) async throws -> Data
}
