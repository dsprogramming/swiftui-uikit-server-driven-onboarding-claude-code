import Foundation

extension InputContent {
    /// Why a number breaks the rules of the step, or nothing when it follows them.
    func problem(with number: Decimal) -> DecimalInputError? {
        guard number >= minimum, number <= maximum else {
            return .outOfRange(minimum: minimum, maximum: maximum)
        }
        // Compared by value, so a zero typed at the end does not count as another digit.
        var exact = number
        var rounded = Decimal()
        NSDecimalRound(&rounded, &exact, decimals, .down)
        return rounded == number ? nil : .tooPrecise(decimals: decimals)
    }
}
