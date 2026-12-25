/// The name of one option of a choice, unique inside its step.
public struct OptionID: Hashable, Sendable {
    public let rawValue: String

    public init(_ rawValue: String) {
        self.rawValue = rawValue
    }
}
