import CourierDomain
import Foundation
import os

public struct FlowRepository: FlowProviding {
    private static let logger = Logger(subsystem: "io.routeready.mobile", category: "configuration")

    private let source: any FlowLoading

    public init(source: any FlowLoading) {
        self.source = source
    }

    public func flow() async -> LoadedFlow {
        do {
            let flow = try FlowReader().read(await source.load())
            for step in flow.skipped {
                let reason = String(describing: step.reason)
                Self.logger.warning("Skipped the step \(step.id.rawValue, privacy: .public): \(reason, privacy: .public)")
            }
            return .ready(flow)
        } catch let FlowError.updateRequired(step, reason) {
            let name = step?.rawValue ?? "without a valid ID"
            Self.logger.error("Cannot show the required step \(name, privacy: .public): \(String(describing: reason), privacy: .public)")
            return .updateRequired
        } catch {
            if !(error is CancellationError), !Task.isCancelled {
                Self.logger.error("Using the built-in flow: \(String(describing: error), privacy: .public)")
            }
            return .ready(BuiltInFlow.value)
        }
    }
}
