import CourierDomain

/// Answers the first plans with the results named in the process environment, and leaves the rest to `fallback`.
///
/// It exists for end-to-end automation, which has to see every answer of a server before there is one.
/// The composition root installs it in debug builds only.
public actor EnvironmentPlanSender: PlanSending {
    /// What automation can ask for, written into the variable with `text`.
    public enum Scripted: Equatable, Sendable {
        case failed
        case rejected(step: String)
        case flowOutOfDate
        /// No answer comes, as on a connection that hangs.
        case waiting

        private static let rejectedPrefix = "rejected:"

        init?(text: String) {
            switch text {
            case "failed": self = .failed
            case "flow_out_of_date": self = .flowOutOfDate
            case "waiting": self = .waiting
            default:
                guard text.hasPrefix(Self.rejectedPrefix) else { return nil }
                self = .rejected(step: String(text.dropFirst(Self.rejectedPrefix.count)))
            }
        }

        var text: String {
            switch self {
            case .failed: "failed"
            case let .rejected(step): Self.rejectedPrefix + step
            case .flowOutOfDate: "flow_out_of_date"
            case .waiting: "waiting"
            }
        }
    }

    /// The variable that carries the results, in the order they are given.
    public static let environmentKey = "ROUTEREADY_PLAN_RESULTS"

    public static func environmentValue(_ results: [Scripted]) -> String {
        results.map(\.text).joined(separator: ",")
    }

    private var scripted: [Scripted]
    private let fallback: any PlanSending

    public init(environment: [String: String], fallback: any PlanSending) {
        let texts = environment[Self.environmentKey]?.split(separator: ",") ?? []
        scripted = texts.compactMap { Scripted(text: String($0)) }
        self.fallback = fallback
    }

    public func send(_ plan: PlanSubmission) async -> PlanResult {
        guard !scripted.isEmpty else { return await fallback.send(plan) }
        switch scripted.removeFirst() {
        case .failed: return .failed
        case let .rejected(step): return .rejected(step: OnboardingStepID(step))
        case .flowOutOfDate: return .flowOutOfDate
        case .waiting:
            // Ends early only when the sending is cancelled.
            try? await Task.sleep(for: .seconds(3600))
            return .failed
        }
    }
}
