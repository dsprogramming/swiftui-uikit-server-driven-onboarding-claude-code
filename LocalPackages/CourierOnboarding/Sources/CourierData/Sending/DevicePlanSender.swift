import CourierDomain
import Foundation
import os

/// Stands in for the server until there is one: it builds the document, sends it nowhere, and accepts the plan.
public struct DevicePlanSender: PlanSending {
    private static let logger = Logger(subsystem: "io.routeready.mobile", category: "plan")

    private let appVersion: String

    public init(appVersion: String) {
        self.appVersion = appVersion
    }

    public func send(_ plan: PlanSubmission) async -> PlanResult {
        do {
            let document = try JSONEncoder().encode(PlanDocumentDTO(plan, appVersion: appVersion))
            Self.logger.info("Built a plan of \(document.count) bytes and sent it nowhere")
            return .accepted
        } catch {
            Self.logger.error("Cannot build the plan: \(String(describing: error), privacy: .public)")
            return .failed
        }
    }
}
