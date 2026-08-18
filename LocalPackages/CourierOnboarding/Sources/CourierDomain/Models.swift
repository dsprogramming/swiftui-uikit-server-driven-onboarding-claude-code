import Foundation

public enum TransportMode: CaseIterable, Hashable, Sendable {
    case bicycle
    case scooter
    case car
}

public enum ServiceArea: CaseIterable, Hashable, Sendable {
    case cityCenter
    case residential
    case mixed
}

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

public struct WeeklyHours: Hashable, Sendable {
    public let value: Decimal

    public init?(value: Decimal, bounds: WeeklyHoursBounds) {
        guard bounds.contains(value) else { return nil }
        self.value = value
    }
}

public struct CapacityConfiguration: Equatable, Sendable {
    public let baseStopsPerHour: Decimal
    public let transportMultipliers: [TransportMode: Decimal]
    public let areaMultipliers: [ServiceArea: Decimal]

    public init?(
        baseStopsPerHour: Decimal,
        transportMultipliers: [TransportMode: Decimal],
        areaMultipliers: [ServiceArea: Decimal]
    ) {
        guard baseStopsPerHour > 0,
              Set(transportMultipliers.keys) == Set(TransportMode.allCases),
              Set(areaMultipliers.keys) == Set(ServiceArea.allCases),
              transportMultipliers.values.allSatisfy({ $0 > 0 }),
              areaMultipliers.values.allSatisfy({ $0 > 0 }) else { return nil }

        self.baseStopsPerHour = baseStopsPerHour
        self.transportMultipliers = transportMultipliers
        self.areaMultipliers = areaMultipliers
    }
}

public struct OnboardingConfig: Equatable, Sendable {
    public let weeklyHoursBounds: WeeklyHoursBounds
    public let capacity: CapacityConfiguration

    public init(weeklyHoursBounds: WeeklyHoursBounds, capacity: CapacityConfiguration) {
        self.weeklyHoursBounds = weeklyHoursBounds
        self.capacity = capacity
    }
}

public struct DeliveryCapacity: Hashable, Sendable {
    public let estimatedStops: Int

    public init(estimatedStops: Int) {
        self.estimatedStops = max(0, estimatedStops)
    }
}
