import CourierDomain

extension WeeklyHoursError {
    var message: String {
        switch self {
        case .empty: "Enter the number of hours you want to deliver each week."
        case .notANumber: "Use a number such as 20 or 12.5."
        case let .outOfBounds(bounds):
            "Choose between \(bounds.minimum.plainText) and \(bounds.maximum.plainText) hours per week."
        }
    }
}
