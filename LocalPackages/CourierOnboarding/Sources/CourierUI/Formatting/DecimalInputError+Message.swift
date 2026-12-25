import CourierDomain

extension DecimalInputError {
    /// The app does not know what the number means, so the message speaks only about the number.
    var message: String {
        switch self {
        case .empty: "Enter a number."
        case .notANumber: "Use digits only, such as 20 or 12.5."
        case let .outOfRange(minimum, maximum): "Choose a number from \(minimum.plainText) to \(maximum.plainText)."
        case .tooPrecise(decimals: 0): "Use a whole number."
        case .tooPrecise(decimals: 1): "Use at most 1 digit after the point."
        case let .tooPrecise(decimals): "Use at most \(decimals) digits after the point."
        }
    }
}
