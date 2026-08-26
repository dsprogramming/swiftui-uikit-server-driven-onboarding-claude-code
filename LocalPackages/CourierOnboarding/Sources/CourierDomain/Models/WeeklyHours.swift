import Foundation

public struct WeeklyHours: Hashable, Sendable {
    public let value: Decimal

    public init?(value: Decimal, bounds: WeeklyHoursBounds) {
        guard bounds.contains(value) else { return nil }
        self.value = value
    }
}
