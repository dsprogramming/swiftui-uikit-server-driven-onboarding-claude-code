public enum WeeklyHoursError: Error, Equatable, Sendable {
    case empty
    case notANumber
    case outOfBounds(WeeklyHoursBounds)
}
