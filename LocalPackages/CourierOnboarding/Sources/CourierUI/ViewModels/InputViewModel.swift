import CourierDomain
import Foundation
import Observation

@MainActor
@Observable
public final class InputViewModel {
    public let content: InputContent
    public private(set) var text = ""
    public private(set) var error: DecimalInputError?

    private let parser: DecimalInputParser
    private let onContinue: (StepAnswer) -> Void

    public init(
        _ content: InputContent,
        answer: StepAnswer?,
        parser: DecimalInputParser,
        onContinue: @escaping (StepAnswer) -> Void
    ) {
        self.content = content
        self.parser = parser
        self.onContinue = onContinue
        if case let .decimal(value) = answer { text = value.plainText }
    }

    public func textChanged(_ value: String) {
        text = value
        error = nil
    }

    public func continueTapped() {
        do {
            onContinue(.decimal(try parser.parse(text, for: content)))
        } catch {
            self.error = error
        }
    }
}
