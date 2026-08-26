@testable import CourierDomain
import Foundation
import Testing

@Suite("Weekly-hours parsing")
struct WeeklyHoursParserTests {
    @Test(arguments: ["12", "12.5", "12,5"])
    func parsesCommonHourFormats(text: String) throws {
        let value = try WeeklyHoursParser(locale: Locale(identifier: "uk_UA"))
            .parse(text, bounds: .standard)

        #expect(value.value >= 12)
        #expect(value.value <= 12.5)
    }

    @Test("Availability rejects partial numbers")
    func rejectsPartialNumbers() {
        #expect(throws: WeeklyHoursError.notANumber) {
            try WeeklyHoursParser(locale: Locale(identifier: "en_US"))
                .parse("20hours", bounds: .standard)
        }
    }
}
