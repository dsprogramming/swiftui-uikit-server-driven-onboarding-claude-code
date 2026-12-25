import CourierDomain

extension StepIcon {
    private static let names: [String: StepIcon] = [
        "bag": .bag,
        "bicycle": .bicycle,
        "car": .car,
        "city": .city,
        "clock": .clock,
        "document": .document,
        "helmet": .helmet,
        "house": .house,
        "map": .map,
        "mix": .mix,
        "phone": .phone,
        "privacy": .privacy,
        "scooter": .scooter,
        "sliders": .sliders,
        "vest": .vest
    ]

    init?(wireName: String) {
        guard let icon = Self.names[wireName] else { return nil }
        self = icon
    }
}
