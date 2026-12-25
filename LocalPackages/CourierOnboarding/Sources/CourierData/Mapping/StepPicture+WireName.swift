import CourierDomain

extension StepPicture {
    private static let names: [String: StepPicture] = [
        "welcome": .welcome,
        "parcel": .parcel,
        "town": .town,
        "clock": .clock,
        "ready": .ready
    ]

    init?(wireName: String) {
        guard let picture = Self.names[wireName] else { return nil }
        self = picture
    }
}
