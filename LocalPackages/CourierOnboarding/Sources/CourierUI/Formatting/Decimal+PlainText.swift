import Foundation

extension Decimal {
    var plainText: String {
        NSDecimalNumber(decimal: self).stringValue
    }
}
