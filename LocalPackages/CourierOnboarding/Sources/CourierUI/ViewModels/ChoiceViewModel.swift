import CourierDomain
import Observation

/// Selects options of a question, one or several; what the question is about is known only to the flow.
@MainActor
@Observable
public final class ChoiceViewModel {
    private enum Kind {
        case one
        case several(minimum: Int)
    }

    public let options: [ChoiceOption]
    public private(set) var selected: Set<OptionID> = []

    private let kind: Kind
    private let onContinue: (StepAnswer) -> Void

    public init(_ content: SingleChoiceContent, answer: StepAnswer?, onContinue: @escaping (StepAnswer) -> Void) {
        options = content.options
        kind = .one
        self.onContinue = onContinue
        if case let .option(option) = answer { selected = [option] }
    }

    public init(_ content: MultiChoiceContent, answer: StepAnswer?, onContinue: @escaping (StepAnswer) -> Void) {
        options = content.options
        kind = .several(minimum: content.minimumSelected)
        self.onContinue = onContinue
        if case let .options(options) = answer { selected = options }
    }

    public var canContinue: Bool {
        switch kind {
        case .one: !selected.isEmpty
        case let .several(minimum): selected.count >= minimum
        }
    }

    public func isSelected(_ option: ChoiceOption) -> Bool {
        selected.contains(option.id)
    }

    public func tap(_ option: ChoiceOption) {
        switch kind {
        case .one: selected = [option.id]
        case .several: selected.formSymmetricDifference([option.id])
        }
    }

    public func continueTapped() {
        guard canContinue else { return }
        switch kind {
        case .one: selected.first.map { onContinue(.option($0)) }
        case .several: onContinue(.options(selected))
        }
    }
}
