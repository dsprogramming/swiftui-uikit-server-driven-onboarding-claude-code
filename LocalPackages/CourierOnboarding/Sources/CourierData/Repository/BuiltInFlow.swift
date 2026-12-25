import CourierDomain

/// The flow for the time when no other one can be read.
enum BuiltInFlow {
    /// It ships inside the app, so a broken one is a broken build, which the package tests stop before a release.
    static let value: FlowDefinition = {
        do {
            return try FlowReader().read(BundledFlowLoader.contents())
        } catch {
            preconditionFailure("Invalid built-in flow: \(error)")
        }
    }()
}
