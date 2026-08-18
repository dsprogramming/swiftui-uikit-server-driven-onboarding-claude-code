import Foundation

public enum WeeklyHoursError: Error, Equatable, Sendable {
    case empty
    case notANumber
    case outOfBounds(WeeklyHoursBounds)
}

public struct WeeklyHoursParser: Sendable {
    private let separators: Set<Character>

    public init(locale: Locale) {
        var accepted: Set<Character> = [".", ","]
        accepted.formUnion(locale.decimalSeparator ?? "")
        separators = accepted
    }

    public func parse(_ text: String, bounds: WeeklyHoursBounds) throws(WeeklyHoursError) -> WeeklyHours {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw .empty }
        guard let value = decimal(from: trimmed) else { throw .notANumber }
        guard let hours = WeeklyHours(value: value, bounds: bounds) else { throw .outOfBounds(bounds) }
        return hours
    }

    private func decimal(from text: String) -> Decimal? {
        var digits = 0
        var separatorsFound = 0
        for character in text {
            if character.isASCII, character.isNumber {
                digits += 1
            } else if separators.contains(character) {
                separatorsFound += 1
            } else {
                return nil
            }
        }
        guard digits > 0, separatorsFound <= 1 else { return nil }
        let normalized = String(text.map { separators.contains($0) ? "." : $0 })
        return Decimal(string: normalized, locale: Locale(identifier: "en_US_POSIX"))
    }
}

public struct CalculateDeliveryCapacityUseCase: Sendable {
    public init() {}

    public func callAsFunction(_ input: CapacityInput, config: OnboardingConfig) -> DeliveryCapacity {
        let transport = config.capacity.transportMultipliers[input.transportMode] ?? 0
        let area = config.capacity.areaMultipliers[input.serviceArea] ?? 0
        var estimate = input.weeklyHours.value * config.capacity.baseStopsPerHour * transport * area
        var rounded = Decimal()
        NSDecimalRound(&rounded, &estimate, 0, .down)
        return DeliveryCapacity(estimatedStops: NSDecimalNumber(decimal: rounded).intValue)
    }
}

public protocol OnboardingDefinitionProviding: Sendable {
    func definition() async -> OnboardingDefinition
}

public struct LoadOnboardingUseCase: Sendable {
    private let provider: any OnboardingDefinitionProviding

    public init(provider: any OnboardingDefinitionProviding) {
        self.provider = provider
    }

    public func callAsFunction() async -> OnboardingDefinition {
        await provider.definition()
    }
}
