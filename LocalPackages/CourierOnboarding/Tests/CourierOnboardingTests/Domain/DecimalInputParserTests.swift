import CourierDomain
import Foundation
import Testing

@Suite("Typed numbers")
struct DecimalInputParserTests {
    @Test(
        "A number accepts either decimal separator whatever the active locale uses",
        arguments: [
            // en_US separates decimals with a period, and uk_UA with a comma.
            ParseCase(locale: "en_US", text: "12", expected: 12),
            ParseCase(locale: "en_US", text: "12.5", expected: 12.5),
            ParseCase(locale: "en_US", text: "12,5", expected: 12.5),
            ParseCase(locale: "uk_UA", text: "12,5", expected: 12.5),
            ParseCase(locale: "uk_UA", text: "12.5", expected: 12.5),
            ParseCase(locale: "uk_UA", text: " 12 ", expected: 12)
        ]
    )
    func parsesCommonFormats(testCase: ParseCase) throws {
        let parser = DecimalInputParser(locale: Locale(identifier: testCase.locale))

        #expect(try parser.parse(testCase.text, for: makeInput()) == testCase.expected)
    }

    @Test("Text that is not one whole number is rejected", arguments: ["20hours", "-20", "1.2.5", "12,5.0", "12,,5", "."])
    func rejectsWhatIsNotANumber(text: String) {
        #expect(throws: DecimalInputError.notANumber) { try parse(text) }
    }

    @Test("Nothing typed is its own error", arguments: ["", "  "])
    func rejectsNothing(text: String) {
        #expect(throws: DecimalInputError.empty) { try parse(text) }
    }

    @Test("Both limits belong to the range", arguments: ["5", "60"])
    func acceptsTheLimits(text: String) throws {
        #expect(try parse(text) == Decimal(string: text))
    }

    @Test("A number outside the limits of the step is rejected", arguments: ["4.99", "60.01", "0"])
    func rejectsANumberOutOfRange(text: String) {
        #expect(throws: DecimalInputError.outOfRange(minimum: 5, maximum: 60)) { try parse(text) }
    }

    @Test("The step decides how many digits may follow the point, and a zero at the end is not one more")
    func limitsTheDigitsAfterThePoint() throws {
        #expect(throws: DecimalInputError.tooPrecise(decimals: 2)) { try parse("12.345") }
        #expect(try parse("12.340") == 12.34)
        #expect(throws: DecimalInputError.tooPrecise(decimals: 0)) { try parse("12.5", decimals: 0) }
        #expect(try parse("12.0", decimals: 0) == 12)
    }

    private func parse(_ text: String, decimals: Int = 2) throws -> Decimal {
        try DecimalInputParser(locale: Locale(identifier: "en_US")).parse(text, for: makeInput(decimals: decimals))
    }

    struct ParseCase: Sendable {
        let locale: String
        let text: String
        let expected: Decimal
    }
}
