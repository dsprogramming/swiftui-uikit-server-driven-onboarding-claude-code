import Foundation

struct CapacityDTO: Decodable {
    let baseStopsPerHour: Decimal
    let transportMultipliers: [String: Decimal]
    let areaMultipliers: [String: Decimal]
}
