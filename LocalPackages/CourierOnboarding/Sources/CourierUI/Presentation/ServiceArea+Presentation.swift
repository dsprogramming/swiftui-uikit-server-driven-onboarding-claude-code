import CourierDomain
import DesignSystem

extension ServiceArea {
    var title: String {
        switch self {
        case .cityCenter: "City center"
        case .residential: "Residential neighborhoods"
        case .mixed: "A mix of both"
        }
    }

    var icon: Icon {
        switch self {
        case .cityCenter: .city
        case .residential: .house
        case .mixed: .mix
        }
    }
}
