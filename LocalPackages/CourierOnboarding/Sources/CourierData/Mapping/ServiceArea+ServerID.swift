import CourierDomain

extension ServiceArea {
    init?(serverID: String) {
        switch serverID {
        case "city_center": self = .cityCenter
        case "residential": self = .residential
        case "mixed": self = .mixed
        default: return nil
        }
    }
}
