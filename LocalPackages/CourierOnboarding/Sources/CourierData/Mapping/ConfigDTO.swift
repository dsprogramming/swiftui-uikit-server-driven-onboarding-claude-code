struct ConfigDTO: Decodable {
    let version: Int
    let weeklyHours: BoundsDTO
    let equipmentRequirements: [String: [String]]
    let capacity: CapacityDTO
}
