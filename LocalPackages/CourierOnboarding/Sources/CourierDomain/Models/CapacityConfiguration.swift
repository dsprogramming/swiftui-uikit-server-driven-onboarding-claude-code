import Foundation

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
