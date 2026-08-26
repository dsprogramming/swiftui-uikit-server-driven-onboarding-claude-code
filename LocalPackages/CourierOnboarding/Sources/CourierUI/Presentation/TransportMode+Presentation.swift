import CourierDomain

extension TransportMode {
    var title: String {
        switch self {
        case .bicycle: "Bicycle"
        case .scooter: "Scooter"
        case .car: "Car"
        }
    }
}
