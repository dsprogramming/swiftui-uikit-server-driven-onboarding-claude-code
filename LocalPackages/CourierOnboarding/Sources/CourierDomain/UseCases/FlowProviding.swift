public protocol FlowProviding: Sendable {
    /// Never fails: a flow the app cannot use is replaced by the built-in one, unless the person has to update the app.
    func flow() async -> LoadedFlow
}
