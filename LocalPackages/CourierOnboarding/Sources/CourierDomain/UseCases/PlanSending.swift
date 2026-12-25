/// Takes a finished plan to whoever keeps it.
public protocol PlanSending: Sendable {
    /// Never throws: whatever goes wrong on the way is `failed`, because the person can do the same about all of it.
    func send(_ plan: PlanSubmission) async -> PlanResult
}
