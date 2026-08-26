enum DataValidationError: Error, Equatable {
    case unsupportedVersion(Int)
    case invalidHoursBounds
    case invalidEquipmentRequirements
    case invalidCapacity
}
