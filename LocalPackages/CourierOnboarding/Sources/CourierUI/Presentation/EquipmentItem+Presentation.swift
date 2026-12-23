import CourierDomain
import DesignSystem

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

    var icon: Icon {
        switch self {
        case .insulatedDeliveryBag: .bag
        case .phoneMount: .phone
        case .protectiveHelmet: .helmet
        case .reflectiveGear: .vest
        case .vehicleDocuments: .document
        }
    }
}
