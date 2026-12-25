import Foundation

/// Where the text of a flow comes from; `FlowRepository` decides what it is worth.
public protocol FlowLoading: Sendable {
    func load() async throws -> Data
}
