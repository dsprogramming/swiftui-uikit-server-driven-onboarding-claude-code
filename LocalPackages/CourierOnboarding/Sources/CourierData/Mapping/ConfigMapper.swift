import CourierDomain

struct ConfigMapper {
    func map(_ dto: ConfigDTO) throws -> OnboardingConfig {
        guard dto.version == Contract.supportedVersion else {
            throw DataValidationError.unsupportedVersion(dto.version)
        }
        guard let bounds = WeeklyHoursBounds(
            minimum: dto.weeklyHours.minimum,
            maximum: dto.weeklyHours.maximum
        ) else { throw DataValidationError.invalidHoursBounds }

        let equipmentRequirements = try dto.equipmentRequirements.mappedToDomainKeys(
            key: TransportMode.init(serverID:),
            value: equipmentItems
        )
        guard let equipment = EquipmentConfiguration(requirements: equipmentRequirements) else {
            throw DataValidationError.invalidEquipmentRequirements
        }

        let transport = try dto.capacity.transportMultipliers.mappedToDomainKeys(
            key: TransportMode.init(serverID:),
            value: { $0 }
        )
        let areas = try dto.capacity.areaMultipliers.mappedToDomainKeys(
            key: ServiceArea.init(serverID:),
            value: { $0 }
        )
        guard let capacity = CapacityConfiguration(
            baseStopsPerHour: dto.capacity.baseStopsPerHour,
            transportMultipliers: transport,
            areaMultipliers: areas
        ) else { throw DataValidationError.invalidCapacity }
        return OnboardingConfig(weeklyHoursBounds: bounds, equipment: equipment, capacity: capacity)
    }

    /// Rejects an unrecognized equipment identifier rather than dropping it.
    /// Equipment is the one option set where an ignored identifier removes a requirement the courier is supposed to confirm, so a typo must reach the built-in fallback instead of shortening the list.
    private func equipmentItems(_ identifiers: [String]) throws(DataValidationError) -> [EquipmentItem] {
        var items: [EquipmentItem] = []
        for identifier in identifiers {
            guard let item = EquipmentItem(serverID: identifier) else {
                throw .unknownEquipmentItem(identifier)
            }
            items.append(item)
        }
        return items
    }
}
