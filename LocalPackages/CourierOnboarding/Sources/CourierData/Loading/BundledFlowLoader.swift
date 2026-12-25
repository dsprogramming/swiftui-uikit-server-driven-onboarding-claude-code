import Foundation

/// Reads the flow that ships with the app, a copy of `contract/built-in-flow.json` in the specification.
public struct BundledFlowLoader: FlowLoading {
    private let delay: Duration

    public init(delay: Duration = .zero) {
        self.delay = delay
    }

    public func load() async throws -> Data {
        if delay > .zero { try await Task.sleep(for: delay) }
        return try Self.contents()
    }

    static func contents() throws -> Data {
        guard let url = Bundle.module.url(forResource: "flow", withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }
        return try Data(contentsOf: url)
    }
}
