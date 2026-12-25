import Foundation

/// Why a typed number is not an answer yet.
public enum DecimalInputError: Error, Equatable, Sendable {
    case empty
    case notANumber
    case outOfRange(minimum: Decimal, maximum: Decimal)
    case tooPrecise(decimals: Int)
}
