@testable import CourierDomain
import Foundation
import Testing

@Suite("Weekly-hours parsing")
struct WeeklyHoursParserTests {
    @Test(
        "Availability accepts either decimal separator whatever the active locale uses",
        arguments: [
            // en_US separates decimals with a period.
            ParseCase(locale: "en_US", text: "12", expected: 12),
            ParseCase(locale: "en_US", text: "12.5", expected: 12.5),
            ParseCase(locale: "en_US", text: "12,5", expected: 12.5),
            // uk_UA separates decimals with a comma.
            ParseCase(locale: "uk_UA", text: "12", expected: 12),
            ParseCase(locale: "uk_UA", text: "12,5", expected: 12.5),
            ParseCase(locale: "uk_UA", text: "12.5", expected: 12.5)
        ]
    )
    func parsesCommonHourFormats(testCase: ParseCase) throws {
        let value = try WeeklyHoursParser(locale: Locale(identifier: testCase.locale))
            .parse(testCase.text, bounds: .standard)

        #expect(value.value == testCase.expected)
    }

    @Test("Availability rejects partial numbers")
    func rejectsPartialNumbers() {
        #expect(throws: WeeklyHoursError.notANumber) {
            try WeeklyHoursParser(locale: Locale(identifier: "en_US"))
                .parse("20hours", bounds: .standard)
        }
    }

    @Test("Availability rejects input carrying more than one decimal separator", arguments: ["1.2.5", "12,5.0", "12,,5"])
    func rejectsRepeatedSeparators(text: String) {
        #expect(throws: WeeklyHoursError.notANumber) {
            try WeeklyHoursParser(locale: Locale(identifier: "uk_UA"))
                .parse(text, bounds: .standard)
        }
    }

    struct ParseCase: Sendable {
        let locale: String
        let text: String
        let expected: Decimal
    }
}
