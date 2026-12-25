/// Shows a step only to couriers who chose one of the named transport modes.
///
/// The current configuration cannot state a condition; version 2 of the flow contract brings a general one.
public struct StepCondition: Equatable, Sendable {
    public let transportModes: Set<TransportMode>

    public init(transportModes: Set<TransportMode>) {
        self.transportModes = transportModes
    }

    func isMet(by session: OnboardingSession) -> Bool {
        session.transportMode.map(transportModes.contains) ?? false
    }
}
