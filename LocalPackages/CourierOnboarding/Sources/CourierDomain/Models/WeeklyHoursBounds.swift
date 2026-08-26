import Foundation

public struct WeeklyHoursBounds: Hashable, Sendable {
    public let minimum: Decimal
    public let maximum: Decimal

    public static let standard = WeeklyHoursBounds(checkedMinimum: 5, maximum: 60)

    public init?(minimum: Decimal, maximum: Decimal) {
        guard minimum > 0, minimum <= maximum else { return nil }
        self.init(checkedMinimum: minimum, maximum: maximum)
    }

    private init(checkedMinimum: Decimal, maximum: Decimal) {
        self.minimum = checkedMinimum
        self.maximum = maximum
    }

    public func contains(_ value: Decimal) -> Bool {
        value >= minimum && value <= maximum
    }
}
