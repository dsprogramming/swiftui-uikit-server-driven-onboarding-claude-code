import CourierDomain

extension ServiceArea {
    var title: String {
        switch self {
        case .cityCenter: "City center"
        case .residential: "Residential neighborhoods"
        case .mixed: "A mix of both"
        }
    }
}
