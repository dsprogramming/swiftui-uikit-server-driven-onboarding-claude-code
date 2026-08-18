import CourierDomain
import Foundation

public struct OnboardingDependencies: Sendable {
    public let hoursParser: WeeklyHoursParser
    public let calculateCapacity: CalculateDeliveryCapacityUseCase

    public init(locale: Locale) {
        hoursParser = WeeklyHoursParser(locale: locale)
        calculateCapacity = CalculateDeliveryCapacityUseCase()
    }
}
