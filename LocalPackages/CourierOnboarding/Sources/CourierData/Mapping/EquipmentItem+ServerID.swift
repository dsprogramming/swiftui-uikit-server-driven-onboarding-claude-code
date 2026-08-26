import CourierDomain

extension EquipmentItem {
    init?(serverID: String) {
        switch serverID {
        case "insulated_delivery_bag": self = .insulatedDeliveryBag
        case "phone_mount": self = .phoneMount
        case "protective_helmet": self = .protectiveHelmet
        case "reflective_gear": self = .reflectiveGear
        case "vehicle_documents": self = .vehicleDocuments
        default: return nil
        }
    }
}
