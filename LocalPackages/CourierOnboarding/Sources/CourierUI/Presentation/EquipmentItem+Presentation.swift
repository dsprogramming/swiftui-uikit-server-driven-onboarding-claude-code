import CourierDomain

extension EquipmentItem {
    var title: String {
        switch self {
        case .insulatedDeliveryBag: "Insulated delivery bag"
        case .phoneMount: "Secure phone mount"
        case .protectiveHelmet: "Protective helmet"
        case .reflectiveGear: "Reflective gear"
        case .vehicleDocuments: "Vehicle documents"
        }
    }

    var systemImage: String {
        switch self {
        case .insulatedDeliveryBag: "shippingbox"
        case .phoneMount: "iphone"
        case .protectiveHelmet: "helmet"
        case .reflectiveGear: "figure.walk"
        case .vehicleDocuments: "doc.text"
        }
    }
}
