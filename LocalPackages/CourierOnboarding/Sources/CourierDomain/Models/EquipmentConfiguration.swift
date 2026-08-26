public struct EquipmentConfiguration: Equatable, Sendable {
    private let requirements: [TransportMode: [EquipmentItem]]

    public init?(requirements: [TransportMode: [EquipmentItem]]) {
        guard Set(requirements.keys) == Set(TransportMode.allCases),
              requirements.values.allSatisfy({ !$0.isEmpty && Set($0).count == $0.count }) else { return nil }
        self.requirements = requirements
    }

    public func items(for transportMode: TransportMode) -> [EquipmentItem] {
        requirements[transportMode] ?? []
    }
}
