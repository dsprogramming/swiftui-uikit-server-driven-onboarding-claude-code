import Foundation

/// Reads a number a person typed and checks it against the rules of the step that asks for it.
public struct DecimalInputParser: Sendable {
    private let separators: Set<Character>

    public init(locale: Locale) {
        var accepted: Set<Character> = [".", ","]
        accepted.formUnion(locale.decimalSeparator ?? "")
        separators = accepted
    }

    public func parse(_ text: String, for input: InputContent) throws(DecimalInputError) -> Decimal {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw .empty }
        guard let value = decimal(from: trimmed) else { throw .notANumber }
        if let problem = input.problem(with: value) { throw problem }
        return value
    }

    private func decimal(from text: String) -> Decimal? {
        var digits = 0
        var separatorsFound = 0
        for character in text {
            if character.isASCII, character.isNumber {
                digits += 1
            } else if separators.contains(character) {
                separatorsFound += 1
            } else {
                return nil
            }
        }
        guard digits > 0, separatorsFound <= 1 else { return nil }
        let normalized = String(text.map { separators.contains($0) ? "." : $0 })
        return Decimal(string: normalized, locale: Locale(identifier: "en_US_POSIX"))
    }
}
