import Observation

@MainActor
@Observable
public final class ChoiceViewModel<Option: Hashable & Sendable> {
    public private(set) var selected: Option?
    public let options: [Option]

    private let onContinue: (Option) -> Void

    public init(options: [Option], selected: Option?, onContinue: @escaping (Option) -> Void) {
        self.options = options
        self.selected = selected
        self.onContinue = onContinue
    }

    public func select(_ option: Option) {
        selected = option
    }

    public func continueTapped() {
        guard let selected else { return }
        onContinue(selected)
    }
}
