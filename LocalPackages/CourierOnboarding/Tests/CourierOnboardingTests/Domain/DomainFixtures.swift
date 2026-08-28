import CourierDomain
import Testing

/// The equipment configuration the domain suites share: every transport mode covered, with a distinct requirement list each.
/// It lives here rather than in each suite so that a change to the domain contract lands in one place.
func makeEquipmentConfiguration() throws -> EquipmentConfiguration {
    try #require(EquipmentConfiguration(requirements: [
        .bicycle: [.insulatedDeliveryBag, .phoneMount],
        .scooter: [.insulatedDeliveryBag, .protectiveHelmet],
        .car: [.insulatedDeliveryBag, .vehicleDocuments]
    ]))
}
