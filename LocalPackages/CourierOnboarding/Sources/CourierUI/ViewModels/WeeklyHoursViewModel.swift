import CourierDomain
import Foundation
import Observation

@MainActor
@Observable
public final class WeeklyHoursViewModel {
    public private(set) var input: String
    public private(set) var error: WeeklyHoursError?

    private let bounds: WeeklyHoursBounds
    private let parser: WeeklyHoursParser
    private let onContinue: (WeeklyHours) -> Void

    public init(
        prefilled: WeeklyHours?,
        bounds: WeeklyHoursBounds,
        parser: WeeklyHoursParser,
        onContinue: @escaping (WeeklyHours) -> Void
    ) {
        input = prefilled.map { NSDecimalNumber(decimal: $0.value).stringValue } ?? ""
        self.bounds = bounds
        self.parser = parser
        self.onContinue = onContinue
    }

    public func inputChanged(_ value: String) {
        input = value
        error = nil
    }

    public func continueTapped() {
        do {
            onContinue(try parser.parse(input, bounds: bounds))
        } catch {
            self.error = error
        }
    }
}
