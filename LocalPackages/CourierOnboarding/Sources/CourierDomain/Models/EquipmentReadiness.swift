public struct EquipmentReadiness: Hashable, Sendable {
    public let transportMode: TransportMode
    public let confirmedItems: Set<EquipmentItem>

    public init?(
        transportMode: TransportMode,
        confirmedItems: Set<EquipmentItem>,
        configuration: EquipmentConfiguration
    ) {
        guard confirmedItems == Set(configuration.items(for: transportMode)) else { return nil }
        self.transportMode = transportMode
        self.confirmedItems = confirmedItems
    }
}
