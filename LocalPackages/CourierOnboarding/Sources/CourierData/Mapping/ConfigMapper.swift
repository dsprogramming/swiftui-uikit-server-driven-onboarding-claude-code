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

        let equipmentRequirements = Dictionary(
            uniqueKeysWithValues: dto.equipmentRequirements.compactMap { key, values in
                TransportMode(serverID: key).map { transportMode in
                    (transportMode, values.compactMap(EquipmentItem.init(serverID:)))
                }
            }
        )
        guard let equipment = EquipmentConfiguration(requirements: equipmentRequirements) else {
            throw DataValidationError.invalidEquipmentRequirements
        }

        let transport = Dictionary(uniqueKeysWithValues: dto.capacity.transportMultipliers.compactMap { key, value in
            TransportMode(serverID: key).map { ($0, value) }
        })
        let areas = Dictionary(uniqueKeysWithValues: dto.capacity.areaMultipliers.compactMap { key, value in
            ServiceArea(serverID: key).map { ($0, value) }
        })
        guard let capacity = CapacityConfiguration(
            baseStopsPerHour: dto.capacity.baseStopsPerHour,
            transportMultipliers: transport,
            areaMultipliers: areas
        ) else { throw DataValidationError.invalidCapacity }
        return OnboardingConfig(weeklyHoursBounds: bounds, equipment: equipment, capacity: capacity)
    }
}
