import CourierDomain

extension TransportMode {
    init?(serverID: String) {
        switch serverID {
        case "bicycle": self = .bicycle
        case "scooter": self = .scooter
        case "car": self = .car
        default: return nil
        }
    }
}
