import CourierDomain
import DesignSystem

extension TransportMode {
    var title: String {
        switch self {
        case .bicycle: "Bicycle"
        case .scooter: "Scooter"
        case .car: "Car"
        }
    }

    var icon: Icon {
        switch self {
        case .bicycle: .bicycle
        case .scooter: .scooter
        case .car: .car
        }
    }

    /// The design draws only the car, so another choice shows its icon beside the parcel.
    var scene: SceneSubject {
        switch self {
        case .car: .car
        case .bicycle, .scooter: .parcel(with: [icon])
        }
    }
}
